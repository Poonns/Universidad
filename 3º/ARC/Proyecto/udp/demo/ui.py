"""TUI de observación del laboratorio existente. Solo biblioteca estándar.

El controlador puede hacer I/O: ni la pantalla ni sus archivos forman parte del
protocolo. Los eventos llegan por logs Docker; no se comparan relojes de PCs.
"""
from __future__ import annotations

from collections import deque
from datetime import datetime, timezone
import json
import math
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import time
import uuid

from demo.events import PREFIX
from lab import ROOT, command, prepare, read, run
from core.runtime import write_json

NA = 'No disponible'


def number(value, digits=0):
    return NA if value is None else f'{value:,.{digits}f}'.replace(',', '_').replace('.', ',').replace('_', '.')


def final_status(report):
    if report.get('valid') is True and not report.get('errors') and not report.get('cleanup_errors'):
        return 'VALIDADA'
    reasons = ' '.join(report.get('errors', []) + [(report.get('server') or {}).get('error') or ''])
    if report.get('cancelled') or report.get('resource_aborted') or 'parada preventiva' in reasons or 'RAM disponible' in reasons:
        return 'ABORTADA'
    return 'INCOMPLETA'


def event_identity(event):
    """Orden de recepción del visor; IDs y grupo originales, sin deducir rutas."""
    stamp = event.get('received_utc_ns', event.get('source_utc_ns', 0))
    clock = datetime.fromtimestamp(stamp/1e9).strftime('%H:%M:%S')
    generator = event['generator']
    label = 'GEN'+generator[1:] if generator.startswith('g') and generator[1:].isdigit() else generator
    return f'[{clock}.{stamp//1000000%1000:03d}] {label} | G{event["group"]:03d} | C{event["client"]:04d}'


def event_text(event, iterations):
    kind = event['kind']; it = event.get('iteration')
    labels = {
        'registro': 'REGISTRO_ACK · identidad confirmada',
        'inicio': 'INICIO recibido',
        'posicion': f'→ POSICION {it}/{iterations}',
        'ack': f'← ACK · it. {it} · {event.get("unique")}/{event.get("expected")} únicos',
        'iteracion_fin': f'✓ RTT it. {it}/{iterations}: {number(event.get("rtt_ms"), 3)} ms'
            + (' · recuperado [ARQ]' if event.get('recovered') else ''),
        'simulacion_fin': '✓ Todas las iteraciones completadas',
        'metricas_envio': '→ METRICAS enviadas',
        'metricas_confirmadas': '✓ METRICAS_ACK recibido',
        'grupo_fin_recibido': '← GRUPO_FIN',
        'grupo_confirmado': '✓ GRUPO_FIN_ACK enviado',
        'timeout': f'[ARQ] Timeout · {event.get("phase")}',
        'reintento': f'[ARQ] Retransmisión · {event.get("phase")} · envío {event.get("attempt")}',
    }
    return event_identity(event) + ' ' + labels.get(kind, kind)


class ScreenLine(str):
    """Texto plano con estilo de presentación; los logs siguen sin ANSI."""
    def __new__(cls, text='', style='body'):
        line = super().__new__(cls, text)
        line.style = style
        return line


def screen_event(event, iterations):
    """Solo mensajes útiles para el vídeo; el evento original no se modifica."""
    prefix = event_identity(event)+'  '
    kind = event['kind']; iteration = event.get('iteration')
    if kind == 'posicion':
        return ScreenLine(prefix + f'→ POSICION enviada {iteration}/{iterations}')
    if kind == 'ack':
        complete = event['unique'] == event['expected']
        label = '✓ ACK completo' if complete else '← ACK parcial'
        return ScreenLine(prefix + f'{label} {event["unique"]}/{event["expected"]} · it. {iteration}',
            'ok' if complete else 'body')
    if kind == 'iteracion_fin':
        suffix = ' · recuperado' if event.get('recovered') else ''
        return ScreenLine(prefix + f'✓ RTT it. {iteration}/{iterations}: {number(event.get("rtt_ms"),3)} ms'+suffix,'ok')
    if kind in ('reintento','timeout'):
        label = 'Retransmisión' if kind == 'reintento' else 'Timeout'
        return ScreenLine(prefix + f'[ARQ] {label} · {event.get("phase", "")}', 'warning')
    if kind == 'metricas_envio':
        return ScreenLine(prefix + '→ METRICAS enviadas')
    if kind == 'metricas_confirmadas':
        return ScreenLine(prefix + '✓ METRICAS_ACK recibido','ok')
    if kind == 'grupo_fin_recibido':
        return ScreenLine(prefix + '← GRUPO_FIN')
    if kind == 'grupo_confirmado':
        return ScreenLine(prefix + '✓ GRUPO_FIN_ACK enviado','ok')
    return None


def with_unit(value, unit, digits=3):
    return NA if value is None else number(value,digits)+' '+unit


class TerminalObserver:
    def __init__(self, folder, *, text=False, stream=None):
        self.folder = Path(folder)
        self.cfg = read(self.folder/'config.json')
        self.manifest = read(self.folder/'manifest.json')
        self.stream = stream or sys.stdout
        self.ansi = not text and self.stream.isatty() and os.environ.get('TERM') != 'dumb'
        self.origin = time.monotonic()
        self.process = None
        self.partial = b''
        self.skipping = False
        self.events = deque(maxlen=80)
        self.undrawn_events = 0
        self.last_event_received_at = None
        self.omitted_screen = 0
        self.progress = {}
        self.position_rates = {}
        self.new_events = []
        self.received = self.omitted = self.bytes_saved = 0
        self.archived = self.archive_omitted = 0
        self.observation_error = None
        self.cache = {}
        self.last_state = None
        self.last_text = -10
        self.last_rate = None
        self.forward_rate = None
        self.trace = (self.folder/'eventos.jsonl').open('x', encoding='utf-8')
        self.names = {g['id'] for g in self.manifest['generators']}
        if self.ansi:
            self.stream.write('\x1b[?25l')

    def cached(self, path):
        path = Path(path)
        try:
            stamp = path.stat().st_mtime_ns
        except OSError:
            return None
        previous = self.cache.get(path)
        if previous is None or previous[0] != stamp:
            previous = (stamp, read(path))
            self.cache[path] = previous
        return previous[1]

    def start(self, base, names):
        self.process = subprocess.Popen(base+['logs','--follow','--no-color','--no-log-prefix']+names,
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        os.set_blocking(self.process.stdout.fileno(), False)

    def accept(self, line):
        if not line.startswith(PREFIX):
            return
        try:
            event = json.loads(line[len(PREFIX):])
            if event['generator'] not in self.names or type(event['client']) is not int or type(event['group']) is not int:
                raise ValueError('origen visual inválido')
            if event['kind'] == 'progress':
                if event['client'] != 0 or event['group'] != 0:
                    raise ValueError('identidad de progreso inválida')
            elif not (1 <= event['client'] <= self.manifest['n'] and
                      1 <= event['group'] <= self.manifest['n']//self.manifest['v']):
                raise ValueError('identidad visual fuera de rango')
            event['received_elapsed'] = time.monotonic()-self.origin
            event['received_utc_ns'] = time.time_ns()
            event['receive_index'] = self.received+1
            encoded = json.dumps(event, ensure_ascii=False)+'\n'
            # El límite del archivo no debe congelar la vista ni las muestras.
            # Nunca borra el prefijo del historial ya almacenado.
            if self.archived >= 20000 or self.bytes_saved+len(encoded.encode()) > 8*1024**2:
                self.archive_omitted += 1
            else:
                self.trace.write(encoded)
                self.bytes_saved += len(encoded.encode())
                self.archived += 1
            self.received += 1
            if event['kind']=='progress':
                previous=self.progress.get(event['generator'])
                if previous and event['sample_end_ns']>previous['sample_end_ns']:
                    self.position_rates[event['generator']] = (
                        (event['completed_iterations']-previous['completed_iterations'])*1e9/
                        (event['sample_end_ns']-previous['sample_end_ns']))
                self.progress[event['generator']]=event
            else:
                self.events.append(event)
                self.new_events.append(event)
                if screen_event(event,self.manifest['i']) is not None:
                    self.last_event_received_at = time.monotonic()
                    self.undrawn_events += 1
        except (ValueError, KeyError, TypeError):
            self.omitted += 1

    def drain(self):
        if self.process is None:
            return
        for _ in range(32):
            try:
                chunk = os.read(self.process.stdout.fileno(), 32768)
            except BlockingIOError:
                break
            if not chunk:
                break
            if self.skipping:
                _, sep, chunk = chunk.partition(b'\n')
                if not sep:
                    continue
                self.skipping = False
            lines = (self.partial+chunk).split(b'\n')
            self.partial = lines.pop()
            for line in lines:
                self.accept(line)
            if len(self.partial) > 8192:
                if self.partial.startswith(PREFIX):
                    self.omitted += 1
                self.partial = b''
                self.skipping = True
        self.trace.flush()

    def snapshot(self):
        n, v, iterations = (self.manifest[k] for k in ('n','v','i'))
        live = self.cached(self.folder/'server/live.json') or {}
        ready = self.cached(self.folder/'server/ready.json') or {}
        server = self.cached(self.folder/'server/server.json') or {}
        gs = [self.cached(self.folder/name/'generator.json') for name in sorted(self.names)]
        observed = [g or self.progress.get(name) for g,name in zip(gs,sorted(self.names))]
        complete_g = all(observed)
        owner = next((w for w in live.get('workers',[]) if w['worker']==0), {})
        registered = server.get('registered_clients', owner.get('registered'))
        started = server.get('started_clients', owner.get('started'))
        metrics = server.get('completed_clients', owner.get('metrics'))
        if not ready:
            state = 'PREPARACIÓN'
        elif registered is None or registered < n:
            state = 'REGISTRO'
        elif not started:
            state = 'PREPARACIÓN'
        elif metrics == n:
            state = 'CIERRE'
        elif metrics:
            state = 'MÉTRICAS (solapadas con la simulación)'
        else:
            state = 'SIMULACIÓN'
        forwarded = sum(w.get('data_forwarded',0) for w in live.get('workers',[]))
        stamp = live.get('at')
        if stamp is not None and self.last_rate is not None and stamp > self.last_rate[0]:
            self.forward_rate = (forwarded-self.last_rate[1])/(stamp-self.last_rate[0])
        if stamp is not None:
            self.last_rate = (stamp, forwarded)
        g_counters = [g['counters'] for g in observed] if complete_g else None
        samples=sum(g.get('latency',{}).get('samples',0) for g in observed if g)
        mean=sum((g.get('latency',{}).get('mean_ms') or 0)*g.get('latency',{}).get('samples',0)
            for g in observed if g)/samples if samples and complete_g else None
        observation = live.get('demo', {})
        omitted_g = sum((g or {}).get('demo_observation',{}).get('omitted',0) for g in observed) if complete_g else None
        coalesced = sum((g or {}).get('demo_observation',{}).get('coalesced_acks',0) for g in observed) if complete_g else None
        emitted = sum((g or {}).get('demo_observation',{}).get('emitted',0) for g in gs)
        missing = max(0,emitted-self.received) if all(gs) else None
        position_rate = sum(0 if g else self.position_rates.get(name,0)
            for g,name in zip(gs,sorted(self.names))) if all(
                g or name in self.position_rates for g,name in zip(gs,sorted(self.names))) else None
        return dict(n=n,v=v,i=iterations,state=state,registered=registered,started=started,metrics=metrics,
            iterations=sum(g['completed_iterations'] for g in observed) if complete_g else None,
            acks=sum(c['ack_unique'] for c in g_counters) if complete_g else None,
            active=max(0,started-metrics) if started is not None and metrics is not None else None,
            groups=server.get('groups_finished'),server=server,generators=gs,
            runtime=server.get('runtime_initial',ready.get('runtime',{})),
            cpu=observation.get('cpu_percent'),rss=observation.get('rss_kib'),
            architecture=observation.get('architecture',[]),rtt_mean=mean,position_rate=position_rate,
            retries=(sum(c['retransmissions'] for c in g_counters)+sum(w.get('retries',0) for w in live.get('workers',[]))) if complete_g else None,
            timeouts=(sum(c['timeouts'] for c in g_counters)+sum(w.get('timeouts',0) for w in live.get('workers',[]))) if complete_g else None,
            drops=sum(s.get('drops',0) for s in live.get('sockets',{}).values()) if live else None,
            omitted_g=omitted_g,missing=missing,coalesced_acks=coalesced)

    def frame(self, model):
        m = model; columns, height = shutil.get_terminal_size((110,30))
        width = max(1,min(110,columns-2))
        gil = m['runtime'].get('gil_enabled')
        architecture = m['architecture']
        verified = (len(architecture)==self.cfg['workers'] and len({w['pid'] for w in architecture})==1
            and all(len({w[k] for w in architecture})==len(architecture) for k in ('native_thread_id','loop_id','socket_inode'))
            and all(w['reuseport_enabled'] and w['gil_enabled'] is False for w in architecture))
        state = m['state'].split(' (')[0]
        title = 'RAC · DEMOSTRACIÓN UDP'
        if self.cfg.get('controlled_loss'):
            title += ' · PÉRDIDA CONTROLADA'
        gil_label = 'desactivado' if gil is False else 'activado' if gil is True else NA
        event_title = 'EVENTOS ASÍNCRONOS'
        quiet = time.monotonic()-(self.last_event_received_at or self.origin)
        if quiet >= 2:
            event_title += f' · Sin nuevos eventos observados: {quiet:.0f} s'
        head = [ScreenLine(title,'title'), ScreenLine('─'*width,'rule'),
            ScreenLine(f'Clientes {number(m["n"])}  ·  Workers {self.cfg["workers"]}  ·  V {m["v"]} / I {m["i"]}  ·  Generadores 5'),
            ScreenLine('Estado: '+state,'strong'),
            ScreenLine(f'GIL {gil_label}  ·  SO_REUSEPORT '+('activo' if verified else 'pendiente'),
                'ok' if gil is False and verified else 'muted'), ScreenLine(),
            ScreenLine(event_title,'title'), ScreenLine('─'*width,'rule')]
        foot = [ScreenLine(), ScreenLine('RESUMEN GLOBAL','title'),ScreenLine('─'*width,'rule'),
            ScreenLine(f'Iteraciones  {number(m["iterations"])} / {number(m["n"]*m["i"])}'),
            ScreenLine(f'ACK únicos   {number(m["acks"])} / {number(m["n"]*m["i"]*(m["v"]-1))}'),
            ScreenLine(f'RTT medio  {with_unit(m["rtt_mean"],"ms")}    ·    Posiciones/s  {number(m["position_rate"],1)}'),
            ScreenLine(f'Retransmisiones  {number(m["retries"])}    ·    Timeouts  {number(m["timeouts"])}',
                'warning' if (m['retries'] or 0)>0 or (m['timeouts'] or 0)>0 else 'body')]
        slots = max(8,min(12,height-16))
        events = [line for event in self.events if (line := screen_event(event,m['i'])) is not None][-slots:]
        if not events:
            events = [ScreenLine('Esperando eventos de clientes…','muted')]
        events += [ScreenLine()]*(slots-len(events))
        lines = head + events + foot
        return [ScreenLine(self.clean(line)[:width],line.style) for line in lines]

    @staticmethod
    def clean(text):
        return ''.join(c if c.isprintable() else ' ' for c in str(text))

    def draw(self, lines):
        # Restablecer antes de borrar: el área vacía usa el fondo nativo, incluso
        # si una ejecución anterior dejó activo algún estilo de la terminal.
        self.stream.write('\x1b[0m\x1b[2J\x1b[H')
        width = shutil.get_terminal_size((110,36)).columns
        styles = dict(body='0',strong='1',title='1;36',ok='1;32',warning='1;33',error='1;31',muted='0',rule='0')
        for line in lines:
            color = styles.get(getattr(line,'style','body'),'0')
            text = self.clean(line)[:max(1,width-1)].rstrip()
            self.stream.write(f'\x1b[{color}m'+text+'\x1b[0m\n')
        self.stream.flush()

    def tick(self, folder, elapsed, rows):
        self.new_events = []
        self.drain()
        model = self.snapshot()
        if self.ansi:
            slots=max(8,min(12,shutil.get_terminal_size((110,30)).lines-16))
            self.omitted_screen += max(0,self.undrawn_events-slots)
            self.undrawn_events = 0
            self.draw(self.frame(model))
        else:
            self.undrawn_events = 0
            for event in self.new_events:
                self.stream.write(event_text(event,model['i'])+'\n')
            if model['state']!=self.last_state or elapsed-self.last_text>=2:
                self.stream.write(f'RAC {model["state"]} · N={model["n"]} V={model["v"]} I={model["i"]} W={self.cfg["workers"]} G=5 · registrados={number(model["registered"])} · métricas={number(model["metrics"])}\n')
                self.last_state,self.last_text=model['state'],elapsed
            self.stream.flush()

    def finish(self, report, metrics=None):
        try:
            self.tick(self.folder,0,[])
            model = self.snapshot()
            lines = summary_lines(self.cfg,self.manifest,report,metrics or {})
            details = detail_lines(self.cfg,self.manifest,report,metrics or {})
            details += [f'Observación: {self.received} recibidos; {number(model["omitted_g"])} omitidos G; {self.omitted} visor; {self.omitted_screen} pantalla; {number(model["missing"])} sin recibir. No son pérdidas UDP.',
                f'ACK intermedios resumidos: {number(model["coalesced_acks"])}. Archivo: {self.archived} tramas; {self.archive_omitted} omitidas al alcanzar 20000 tramas/8 MiB. Sin reproducción diferida.',
                'Traza: '+str(self.folder/'eventos.jsonl'), 'Estado final: '+final_status(report)]
            if self.cfg.get('controlled_loss'):
                lines.insert(0,ScreenLine('PÉRDIDA CONTROLADA · NO ES UN BENCHMARK','warning'))
                details.insert(0,'PRUEBA DE PÉRDIDA CONTROLADA · SEPARADA DE BENCHMARKS')
            (self.folder/'resumen-detallado.txt').write_text('\n'.join(details)+'\n',encoding='utf-8')
            if self.ansi:
                self.draw(lines)
            else:
                self.stream.write('\n'+'\n'.join(lines)+'\n');self.stream.flush()
            write_json(self.folder/'observacion.json',dict(received=self.received,omitted_viewer=self.omitted,
                omitted_generators=model['omitted_g'],not_received=model['missing'],
                coalesced_acks=model['coalesced_acks'],omitted_screen=self.omitted_screen,
                pending_screen=0,archived=self.archived,omitted_archive=self.archive_omitted,
                live_window="últimos 8–12 eventos reales; sin reproducción",
                observation_error=self.observation_error,order='orden de recepción en el controlador; sin orden global perfecto'))
        finally:
            if self.process is not None:
                if self.process.poll() is None:
                    self.process.terminate()
                try:self.process.wait(timeout=3)
                except subprocess.TimeoutExpired:self.process.kill();self.process.wait()
                self.process.stdout.close()
            self.trace.close()
            if self.ansi:
                self.stream.write('\x1b[0m\x1b[?25h');self.stream.flush()


def detail_lines(cfg, manifest, report, measured):
    s=report.get('server') or {};gs=[g for g in (report.get('generators') or {}).values() if g]
    complete_g=len(gs)==len(manifest['generators']);n,v,i=(manifest[k] for k in ('n','v','i'))
    counters=[g.get('counters',{}) for g in gs]+[s.get('counters',{})]
    def total(key):return sum(c.get(key,0) for c in counters) if s and complete_g else None
    def gen(key):return sum(g.get(key,0) for g in gs) if complete_g else None
    latency=measured.get('latency',{});state=final_status(report)
    lines=[f'RAC · FINALIZADO · {state}',f'N={n} · V={v} · I={i} · W={cfg["workers"]} · Generadores=5',
        f'INTEGRIDAD | Registrados {number(s.get("registered_clients"))}/{n} · Iniciados {number(s.get("started_clients"))}/{n}',
        f'Iteraciones {number(gen("completed_iterations"))}/{n*i} · ACK únicos {number(sum(g["counters"]["ack_unique"] for g in gs) if complete_g else None)}/{n*i*(v-1)}',
        f'Métricas recibidas {number(s.get("completed_clients"))}/{n} · Confirmadas {number(gen("metrics_confirmed_clients"))}/{n}',
        f'Grupos finalizados {number(s.get("groups_finished"))}/{n//v} · Confirmaciones de grupo {number(s.get("group_done_acks"))}/{n}',
        f'Generadores finalizados {len((s.get("distributed") or {}).get("released_generators",[]))}/5',
        f'RENDIMIENTO | RTT medio/p95/p99: {number(latency.get("mean_ms"),3)} / {number(latency.get("p95_ms"),3)} / {number(latency.get("p99_ms"),3)} ms',
        'RTT mínimo/máximo por grupo: No disponible (el servidor conserva medias por grupo).',
        f'Simulación: {number(measured.get("simulation_seconds"),3)} s · POSITION completas/s: {number(measured.get("position_per_second"),3)}',
        f'Reenvíos DATA/s: {number(measured.get("server_data_tx_per_second"),3)} · Total con cierre/retención: {number(report.get("wall_seconds"),3)} s',
        f'CPU S en simulación: {number(measured.get("server_cpu_simulation_percent"),1)} % (100%=1 núcleo) · RSS pico S: {number((measured.get("server_peak_rss_kib") or 0)/1024 if measured.get("server_peak_rss_kib") is not None else None,1)} MiB',
        'RSS pico G (MiB): '+', '.join(f'{g}: {number(value/1024 if value is not None else None,1)}' for g,value in measured.get('generator_peak_rss_kib',{}).items()),
        'CPU G en simulación (%): '+', '.join(f'{g}: {number(value,1)}' for g,value in measured.get('generator_cpu_simulation_percent',{}).items()),
        f'FIABILIDAD | Retransmisiones {number(total("retransmissions"))} · Timeouts {number(total("timeouts"))}',
        f'Duplicados sin nuevo progreso: ACK {number(total("ack_duplicates"))} / POSICION {number(total("position_duplicates"))} / METRICAS {number(total("metrics_duplicates"))}',
        f'Descartes UDP S {number(report.get("socket_drops_S"))} · RcvbufErrors G: '+(str(report.get('socket_rcvbuf_errors_G')) if report.get('socket_rcvbuf_errors_G') is not None else NA),
        f'Errores protocolo {number(total("protocol_errors"))} · Socket {number(total("socket_errors"))} · Fallos {number(total("failures"))}']
    rows=s.get('workers',[])
    runtime=s.get('runtime_final',{})
    if rows:
        distinct='/'.join(str(len({w[k] for w in rows})) for k in ('native_thread_id','loop_id','socket_inode'))
        lines.append('PARALELISMO | '+str(len({w['pid'] for w in rows}))+' proceso S · hilos/loops/sockets distintos: '+distinct+' · GIL '+('desactivado' if runtime.get('gil_enabled') is False else NA))
        for w in rows:
            lines.append(f'Worker {w["worker"]}: RX UDP {w["counters"]["datagrams_received"]} · RX DATA {w["data_received"]}'+(' · SO_REUSEPORT activo' if w.get('reuseport_enabled') else ''))
    if report.get('errors') or report.get('cleanup_errors'):
        lines.append('Diagnóstico: '+'; '.join(report.get('errors',[])+report.get('cleanup_errors',[])))
    if s.get('error'):lines.append('Servidor: '+s['error'])
    return lines


def summary_lines(cfg, manifest, report, measured):
    """Pantalla final compacta. Lee los mismos informes, sin alterar sus datos."""
    width = max(1,min(110,shutil.get_terminal_size((110,30)).columns-2))
    narrow = width < 96
    n,v,i = (manifest[k] for k in ('n','v','i'))
    server = report.get('server') or {}
    generators = [g for g in (report.get('generators') or {}).values() if g]
    complete = len(generators)==len(manifest['generators'])
    counters = [g.get('counters',{}) for g in generators]+[server.get('counters',{})]
    def total(key):
        return sum(c.get(key,0) for c in counters) if server and complete else None
    def gen(key):
        return sum(g.get(key,0) for g in generators) if complete else None
    def combined(keys):
        values = [total(key) for key in keys]
        return sum(values) if all(value is not None for value in values) else None
    def ratio(value,expected):
        return number(value)+' / '+number(expected)
    latency = measured.get('latency') or {}
    distributed = server.get('distributed') or {}
    released = distributed.get('released_generators')
    integrity = [
        ('Clientes' if narrow else 'Clientes registrados',ratio(server.get('registered_clients'),n),'body'),
        ('Iteraciones' if narrow else 'Iteraciones completadas',ratio(gen('completed_iterations'),n*i),'body'),
        ('ACK únicos',ratio(sum(g['counters'].get('ack_unique',0) for g in generators) if complete else None,n*i*(v-1)),'body'),
        ('Métricas' if narrow else 'Métricas confirmadas',ratio(gen('metrics_confirmed_clients'),n),'body'),
        ('Grupos' if narrow else 'Grupos finalizados',ratio(server.get('groups_finished'),n//v),'body'),
        ('Generadores' if narrow else 'Generadores finalizados',ratio(len(released) if released is not None else None,len(manifest['generators'])),'body')]
    performance = [
        ('RTT medio',with_unit(latency.get('mean_ms'),'ms'),'body'),
        ('RTT p95',with_unit(latency.get('p95_ms'),'ms'),'body'),
        ('RTT p99',with_unit(latency.get('p99_ms'),'ms'),'body'),
        ('Duración',with_unit(measured.get('simulation_seconds'),'s'),'body'),
        ('Posiciones/s',number(measured.get('position_per_second'),3),'body')]
    duplicate_count = combined(('ack_duplicates','position_duplicates','metrics_duplicates'))
    error_count = combined(('protocol_errors','socket_errors','failures'))
    reliability = [(label,number(value),'warning' if (value or 0)>0 else 'body') for label,value in (
        ('Retransmisiones',total('retransmissions')),('Timeouts',total('timeouts')),('Duplicados',duplicate_count))]
    reliability.append(('Errores',number(error_count),'error' if (error_count or 0)>0 else 'body'))
    workers = server.get('workers') or []
    gil = (server.get('runtime_final') or {}).get('gil_enabled')
    reuse = [worker.get('reuseport_enabled') for worker in workers]
    reuse_label = 'activo' if reuse and all(value is True for value in reuse) else 'inactivo' if False in reuse else NA
    parallelism = [
        ('Proceso S' if narrow else 'Proceso servidor',number(len({w['pid'] for w in workers}) if workers else None),'body'),
        ('Workers',number(len(workers) if workers else None),'body'),
        ('GIL','desactivado' if gil is False else 'activado' if gil is True else NA,'ok' if gil is False else 'error' if gil is True else 'muted'),
        ('SO_REUSEPORT',reuse_label,'ok' if reuse_label=='activo' else 'warning' if reuse_label=='inactivo' else 'muted')]
    def table(rows,columns):
        label_width = max(len(label) for label,_,_ in rows)
        result = []
        for label,value,style in rows:
            text = label.ljust(label_width)+'  '+value
            # Si la terminal es extremadamente estrecha, conservar el valor en
            # una línea siguiente en vez de recortar las cifras.
            if len(text)>columns:
                result.extend((ScreenLine(label,style),ScreenLine(value,style)))
            else:
                result.append(ScreenLine(text,style))
        return result
    def blocks(left_title,left,right_title,right):
        if width < 78:
            return [ScreenLine(left_title,'title'),ScreenLine('─'*width,'rule')]+table(left,width)+[
                ScreenLine(),ScreenLine(right_title,'title'),ScreenLine('─'*width,'rule')]+table(right,width)
        columns=(width-3)//2
        a,b=table(left,columns),table(right,columns)
        lines=[ScreenLine(left_title.ljust(columns)+' │ '+right_title,'title'),
            ScreenLine('─'*columns+' ┼ '+'─'*columns,'rule')]
        for index in range(max(len(a),len(b))):
            first=a[index] if index<len(a) else ScreenLine()
            second=b[index] if index<len(b) else ScreenLine()
            styles={first.style,second.style}
            style=next((s for s in ('error','warning','ok') if s in styles),'body')
            lines.append(ScreenLine(first.ljust(columns)+' │ '+second,style))
        return lines
    state=final_status(report)
    lines=[ScreenLine('RAC · RESUMEN FINAL','title'),
        ScreenLine(f'N {number(n)} · W {cfg["workers"]} · V {v} · I {i} · Generadores {len(manifest["generators"])}'),
        ScreenLine('═'*width,'rule'),ScreenLine()]
    lines+=blocks('INTEGRIDAD',integrity,'RENDIMIENTO',performance)
    lines+=[ScreenLine()]+blocks('FIABILIDAD',reliability,'PARALELISMO',parallelism)
    lines+=[ScreenLine(),ScreenLine('ESTADO FINAL','title'),ScreenLine('═'*width,'rule'),
        ScreenLine(('✓ ' if state=='VALIDADA' else '✗ ')+state,'ok' if state=='VALIDADA' else 'error')]
    return lines


def single_case(args):
    """Una ejecución del controlador existente, con el preflight de benchmark."""
    from benchmark import ResourceGuard, environment, host_memory, metrics, read_image, resource_forecast
    from core.distributed_config import DEFAULT_LOAD, make_manifest
    n=args.clients[0]
    load={key:getattr(args,key) for key in DEFAULT_LOAD}
    make_manifest(n,5,neighbors=args.neighbors,iterations=args.iterations,**load)
    folder=Path(args.out).resolve() if args.out else ROOT/'resultados'/(
        ('demo-perdidas-' if args.demo_loss else 'demo-' if args.demo else 'simulacion-')+
        datetime.now(timezone.utc).strftime('%Y%m%d-%H%M%S')+'-'+uuid.uuid4().hex[:6])
    if folder.exists():raise ValueError('usar --out nuevo; no se sobrescriben resultados')
    observer=None;measured={};report=dict(valid=False,status='incomplete',errors=[],cleanup_errors=[])
    mode=dict(enabled=True,controlled_loss=args.demo_loss,performance_reference=False) if args.demo else None
    if mode:report['demonstration']=mode
    previous={}
    def cancel(*_):raise KeyboardInterrupt
    try:
        for sig in (signal.SIGINT,signal.SIGTERM):previous[sig]=signal.signal(sig,cancel)
        folder.parent.mkdir(parents=True,exist_ok=True)
        command(['docker','compose','version'])  # comprobar dependencia real del laboratorio
        images=dict(server_image=read_image(args.server_image),generator_image=read_image(args.generator_image))
        command(['docker','run','--rm',images['server_image'],'--check-runtime'])
        env=environment(images['server_image']);host=host_memory()
        port_range=args.port_range or ('10240 65535' if math.ceil(n/5)+128>int(env['ports'][1])-int(env['ports'][0])+1 else None)
        ports=(int(port_range.split()[1])-int(port_range.split()[0])+1) if port_range else int(env['ports'][1])-int(env['ports'][0])+1
        forecast=resource_forecast(n,env['vm']['memavailable_bytes'],env['vm']['memtotal_bytes'],read(ROOT/'core/capacity.json') or [],ports)
        if env['docker']['NCPU']<min(args.workers,6):
            forecast.update(allowed=False,reason='CPU de la VM insuficiente para el perfil de workers solicitado')
        if host.get('available_percent',100)<8:
            forecast.update(allowed=False,reason='memoria disponible macOS <8%')
        if not forecast['allowed']:
            folder.mkdir(parents=True)
            report.update(status='aborted',resource_aborted=True,errors=[forecast['reason']])
            write_json(folder/'preflight.json',dict(environment=env,host=host,forecast=forecast,port_range=port_range))
            write_json(folder/'result.json',report)
            print('RAC · ABORTADA antes del arranque: '+forecast['reason']+' · '+str(folder),flush=True)
            return 1
        prepare(folder,n,**images,workers=args.workers,deadline=args.deadline,observe=True,
            generators=5,generator_memory=args.generator_memory,minimum_vm_available_mib=1024,
            neighbors=args.neighbors,iterations=args.iterations,port_range=port_range,
            demo=args.demo,demo_loss=args.demo_loss,**load)
        write_json(folder/'preflight.json',dict(environment=env,host=host,forecast=forecast,port_range=port_range))
        if args.demo:observer=TerminalObserver(folder,text=args.demo_text)
        report=run(folder,stop_check=ResourceGuard(folder),observer=observer)
        if mode:report['demonstration']=mode
        measured=metrics(folder,report)
        if mode:measured['demonstration']=mode
        write_json(folder/'metrics.json',measured)
        return 0 if report['valid'] else 1
    except KeyboardInterrupt:
        folder.mkdir(parents=True,exist_ok=True)
        report.update(valid=False,status='cancelled',cancelled=True)
        report['errors'].append('ejecución cancelada por el controlador')
        return 130
    except Exception as exc:
        folder.mkdir(parents=True,exist_ok=True)
        report.update(valid=False,status='incomplete')
        report['errors'].append(f'{type(exc).__name__}: {exc}')
        return 1
    finally:
        if folder.exists():
            # Si falló antes de run, conservar el diagnóstico; jamás convertirlo en éxito.
            write_json(folder/'result.json',report)
        try:
            if observer is not None:
                try:observer.finish(report,measured)
                except OSError as exc:
                    write_json(folder/'observacion-error.json',dict(error=str(exc),protocol_result=report.get('status')))
            elif folder.exists() and not report.get('resource_aborted'):
                print(json.dumps(dict(status=final_status(report),out=str(folder),valid=report.get('valid'),errors=report['errors']),ensure_ascii=False),flush=True)
        finally:
            for sig,handler in previous.items():signal.signal(sig,handler)
