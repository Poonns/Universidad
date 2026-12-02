"""Pérdidas controladas de demo; reutiliza el ARQ y el generador actuales."""
from core.client import SimulationClient
from core.protocol import MSG_POSITION, MSG_METRICS, decode_message
import run_clients
from core import generator_profile


class FaultTransport:
    def __init__(self, underlying, decide):
        self.underlying, self.decide = underlying, decide

    def sendto(self, data, addr=None):
        action = self.decide(decode_message(data), addr)
        if action == "drop":
            return
        self.underlying.sendto(data, addr) if addr is not None else self.underlying.sendto(data)
        if action == "duplicate":
            self.underlying.sendto(data, addr) if addr is not None else self.underlying.sendto(data)

    def get_extra_info(self, name, default=None):
        return self.underlying.get_extra_info(name, default)

    def close(self):
        self.underlying.close()



def faulty_clients(decide):
    class FaultClient(SimulationClient):
        def _send(self, msg):
            if not isinstance(self.transport, FaultTransport):
                self.transport = FaultTransport(self.transport, decide)
            super()._send(msg)
    return FaultClient



def main():
    pending = {MSG_POSITION, MSG_METRICS}

    def decide(msg, addr):
        if msg['origen'] == 1 and msg['tipo'] in pending:
            pending.remove(msg['tipo'])
            return 'drop'

    factory = faulty_clients(decide)
    original = run_clients.ClientGenerator

    def observed_generator(*args, **kwargs):
        kwargs['client_factory'] = factory
        return original(*args, **kwargs)

    run_clients.ClientGenerator = observed_generator
    try:
        return generator_profile.main()
    finally:
        run_clients.ClientGenerator = original


if __name__ == '__main__':
    raise SystemExit(main())
