"""Muestra rotatoria optativa; stdout atómico no bloqueante y tasa acotada.

No transporta mensajes del protocolo ni participa en sus confirmaciones. En Docker
stdout es un pipe; si no lo es, se omiten eventos en vez de hacer I/O bloqueante.
"""
from __future__ import annotations

import fcntl
import asyncio
import json
import os
import stat
import time

PREFIX = b'RAC_DEMO '
SAMPLE_SIZE = 2
SAMPLE_LEASE = 2.0
EVENT_RATE = 12.0
EVENT_BURST = 64


class EventWriter:
    def __init__(self, n, v, generator, *, fd=1, limit=None):
        self.generator, self.fd, self.limit = generator, fd, limit
        self.sequence = self.emitted = self.omitted = 0
        self.coalesced_acks = self.rate_omitted = self.transport_omitted = 0
        self.selections = self.rotations = 0
        self.active = {}  # como máximo dos clientes; grupo leído de REGISTER_ACK
        self.closing = {}  # como máximo dos colas de cierre, sin retener toda la muestra
        self.selection_tokens = 2.0
        self.selection_at = self.event_at = time.monotonic()
        self.event_tokens = float(EVENT_BURST)
        self.retried = set()
        self.flags = None
        self.pipe_buf = 512
        self.enabled = False
        try:
            if stat.S_ISFIFO(os.fstat(fd).st_mode):
                self.flags = fcntl.fcntl(fd, fcntl.F_GETFL)
                self.pipe_buf = min(4096, os.fpathconf(fd, 'PC_PIPE_BUF'))
                fcntl.fcntl(fd, fcntl.F_SETFL, self.flags | os.O_NONBLOCK)
                self.enabled = True
        except (OSError, ValueError):
            self.close()

    @property
    def client_ids(self):
        return frozenset(self.active)

    def retire(self, client, *, closing=False):
        """Solo cambia enlaces del observador; nunca el estado de la simulación."""
        self.active.pop(client.client_id, None)
        self.retried = {key for key in self.retried if key[0] != client.client_id}
        if closing:
            if len(self.closing) >= SAMPLE_SIZE:
                _, previous = self.closing.popitem()
                previous.demo_observer = None
            self.closing[client.client_id] = client
        else:
            client.demo_observer = None
        self.rotations += 1

    def consider(self, client):
        """O(2), solo tras registro o ante un envío POSITION real ya admitido.

        La concesión evita que clientes esperando turno monopolicen la muestra.
        No recorre los N clientes ni añade tareas, timers o esperas al protocolo.
        """
        if not client.client_id or getattr(client, 'success', False) or getattr(client, 'error', None):
            return
        now = time.monotonic()
        for previous, since in tuple(self.active.values()):
            if getattr(previous, 'metrics_ack_received', False):
                self.retire(previous, closing=not getattr(previous, 'success', False))
            elif now-since >= SAMPLE_LEASE or getattr(previous, 'error', None):
                self.retire(previous)
        if client.client_id in self.active or client.client_id in self.closing:
            return
        if len(self.active) >= SAMPLE_SIZE:
            return
        # Preferir grupos distintos, pero permitir el último grupo activo tras 0,5 s.
        if any(c.group_id == client.group_id and now-since < .5 for c,since in self.active.values()):
            return
        self.selection_tokens = min(2.0, self.selection_tokens+(now-self.selection_at)*2)
        self.selection_at = now
        if self.selection_tokens < 1:
            return
        self.selection_tokens -= 1
        self.active[client.client_id] = (client, now)
        client.demo_observer = self
        self.selections += 1

    def emit(self, client, kind, **fields):
        active = client.client_id in self.active
        if not active and not (client.client_id in self.closing and kind in (
                'grupo_fin_recibido', 'grupo_confirmado')):
            return
        try:
            if kind == 'ack' and fields['unique'] not in (1,max(1,fields['expected']//2),fields['expected']):
                self.coalesced_acks += 1
                return
            phase = fields.get('phase', '')
            if phase.startswith('posición '):
                fields.setdefault('iteration', int(phase.split()[-1]))
            key = (client.client_id, fields.get('iteration'))
            if kind == 'reintento' and len(self.retried) < 256:
                self.retried.add(key)
            if kind == 'iteracion_fin':
                fields['recovered'] = key in self.retried
            self.write(client.client_id, client.group_id, kind, fields)
            if kind == 'metricas_confirmadas':
                self.retire(client, closing=True)
            elif kind == 'grupo_confirmado':
                self.closing.pop(client.client_id, None)
                if client.client_id not in self.active:
                    client.demo_observer = None
        except (ValueError, TypeError):
            self.omitted += 1

    def write(self, client_id, group_id, kind, fields):
        self.sequence += 1
        try:
            if self.limit is not None and self.sequence > self.limit:
                self.omitted += 1
                return
            # Presupuesto temporal renovable: no deja de observar al agotar 4096.
            # progress tiene su propio ritmo de 1 Hz y comunica también omisiones.
            if kind != 'progress':
                now = time.monotonic()
                self.event_tokens = min(EVENT_BURST,self.event_tokens+(now-self.event_at)*EVENT_RATE)
                self.event_at = now
                if self.event_tokens < 1:
                    self.omitted += 1
                    self.rate_omitted += 1
                    return
                self.event_tokens -= 1
            row = dict(generator=self.generator, client=client_id, group=group_id,
                kind=kind, sequence=self.sequence, source_monotonic_ns=time.monotonic_ns(),
                source_utc_ns=time.time_ns(), **fields)
            packet = PREFIX + json.dumps(row, ensure_ascii=False, separators=(',', ':')).encode() + b'\n'
            # <= PIPE_BUF + O_NONBLOCK: se escribe entero o EAGAIN, nunca espera.
            if not self.enabled or len(packet) > self.pipe_buf or os.write(self.fd, packet) != len(packet):
                self.omitted += 1
                self.transport_omitted += 1
            else:
                self.emitted += 1
        except (OSError, ValueError, TypeError):
            self.omitted += 1
            self.transport_omitted += 1

    async def progress(self, clients):
        """1 Hz, contadores existentes, lectura por tramos con cesión del loop.

        Es un muestreo durante un intervalo, no un snapshot global simultáneo.
        No añade contadores a cada datagrama ni threads al generador.
        """
        begin = time.monotonic_ns()
        values = dict(registered_clients=0, started_clients=0, completed_iterations=0,
            metrics_confirmed_clients=0, completed_clients=0)
        counters = dict(ack_unique=0,retransmissions=0,timeouts=0)
        latency_sum = 0.
        for offset in range(0,len(clients),128):
            for c in clients[offset:offset+128]:
                values['registered_clients'] += bool(c.client_id)
                values['started_clients'] += c.simulation_at is not None
                values['completed_iterations'] += c.completed_iterations
                values['metrics_confirmed_clients'] += c.metrics_ack_received
                values['completed_clients'] += c.success
                latency_sum += c.latency_sum_ms
                for key in counters:
                    counters[key] += getattr(c.stats,key)
            await asyncio.sleep(0)  # cede solo la tarea observadora
        count=values['completed_iterations']
        self.write(0,0,'progress',dict(**values,counters=counters,
            latency=dict(samples=count,mean_ms=latency_sum/count if count else None),
            sample_begin_ns=begin,sample_end_ns=time.monotonic_ns(),demo_observation=self.report()))

    def report(self):
        return dict(selected_client_ids=sorted(self.client_ids), emitted=self.emitted,
            omitted=self.omitted, attempted=self.sequence, event_limit=self.limit,
            nonblocking_pipe=self.enabled,coalesced_acks=self.coalesced_acks,
            selections=self.selections,rotations=self.rotations,
            active_limit=SAMPLE_SIZE,closing_client_ids=sorted(self.closing),
            rate_omitted=self.rate_omitted,transport_omitted=self.transport_omitted,
            events_per_second=EVENT_RATE,event_burst=EVENT_BURST)

    def close(self):
        for client,_ in self.active.values():
            client.demo_observer = None
        for client in self.closing.values():
            client.demo_observer = None
        if self.flags is not None:
            try:
                fcntl.fcntl(self.fd, fcntl.F_SETFL, self.flags)
            except OSError:
                pass
            self.flags = None
