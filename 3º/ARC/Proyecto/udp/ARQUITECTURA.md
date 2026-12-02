# RAC — Implementación y ejecución

Implementación actual de la simulación UDP: un servidor paralelo y cinco generadores independientes. Solo necesita la biblioteca estándar de Python; Docker aporta Linux y CPython 3.14 free-threaded. El controlador `lab.py` se ejecuta en el ordenador anfitrión y no participa en el tráfico del protocolo.

## Estructura y responsabilidades

| Archivo o carpeta | Función en ejecución |
|---|---|
| `lab.py` | Manifiesto, Compose, supervisión, demo y certificación de integridad. |
| `server_parallel.py` | Único proceso servidor; workers con hilo, event loop asyncio y socket propios. |
| `run_clients.py` | Un proceso asyncio por generador; crea sus N locales y usa N global al registrar. |
| `benchmark.py` | Medición, protección de recursos y campañas comparables W6/W8. |
| `core/registration.py` | Registro y control propietario del worker 0, reutilizados por el servidor paralelo; no es otro servidor ejecutable. |
| `core/client.py`, `core/protocol.py`, `core/runtime.py` | Estado del cliente, contrato de mensajes, ARQ, pacing y contadores. |
| `core/distributed_config.py`, `core/remote_control.py` | Manifiesto global, certificados y cierre de generadores por UDP. |
| `core/parallel_runtime.py`, `core/observability.py` | Rutas compartidas, avisos de control y observación de Linux. |
| `core/generator_profile.py` | Mide CPU/RSS del propio proceso generador; entrypoint de su imagen. |
| `core/capacity.json` | Cuatro puntos de calibración de memoria usados por el preflight. Se conserva su contenido para no cambiar la protección de recursos; no contiene informes ni logs de ejecuciones. |
| `demo/` | TUI, exportación de eventos y pérdidas controladas, activadas solo mediante demo. |
| `Dockerfile`, `.dockerignore`, `.gitignore` | Construcción y exclusión de resultados/cachés. |

No se incluyen resultados, tests, lanzadores antiguos ni una segunda implementación del servidor. Los resultados se crean en cada ejecución y se pueden eliminar después de consultarlos.

## Clases principales

```mermaid
---
config:
  look: classic
  theme: default
---
classDiagram
    direction LR
    class ParallelServer {
        <<servidor único>>
    }
    class Worker {
        <<hilo + asyncio + socket>>
    }
    class RegistrationServer {
        <<coordinador worker 0>>
    }
    class ClientGenerator {
        <<proceso generador>>
    }
    class SimulationClient {
        <<estado de un cliente>>
    }
    ParallelServer "1" *-- "W" Worker : gestiona
    Worker "1" *-- "0..1" RegistrationServer : solo worker 0
    ClientGenerator "1" *-- "N local" SimulationClient : ejecuta
    SimulationClient ..> Worker : datagramas UDP
```

*El servidor gestiona W workers y solo el worker 0 posee el coordinador de registro y cierre. Cada generador ejecuta sus clientes mediante asyncio; no crea un hilo por cliente. El estado común de control se reutiliza por herencia, sin abrir otro receptor.*

## Funcionamiento global

```mermaid
---
config:
  look: classic
  theme: default
  flowchart:
    wrappingWidth: 300
---
flowchart LR
    subgraph A["Preparación"]
        direction TB
        R["REGISTRO<br/>REGISTRO_ACK"] --> W["Worker 0<br/>identidad y rutas"]
        W --> S["Workers listos<br/>INICIO / INICIO_ACK"]
    end
    subgraph B["Simulación y cierre"]
        direction TB
        D["I iteraciones asíncronas<br/>POSICION y ACK vía servidor"] --> M["METRICAS<br/>METRICAS_ACK"]
        M --> F["GRUPO_FIN / GRUPO_FIN_ACK<br/>certificado y FIN de los G"]
    end
    A --> B
```

*Solo el worker 0 recibe durante el registro inicial. Después, el kernel Linux reparte los datagramas mediante SO_REUSEPORT directamente a los sockets de los workers, que reenvían POSICION y ACK sin una cola central DATA. Las iteraciones son independientes entre clientes; GRUPO_FIN nunca sustituye a METRICAS_ACK.*

## Construir las imágenes

Desde `Proyecto/`, con Docker Engine y Docker Compose disponibles:

```bash
docker build --target server -t arc-udp-server:final udp
docker build --target generator -t arc-udp-generator:final udp
docker run --rm arc-udp-server:final --check-runtime
```

El Dockerfile compila CPython 3.14.10 con `--disable-gil`. El servidor rechaza un runtime que no sea Linux/free-threaded o tenga el GIL activado. Los generadores conservan `PYTHON_GIL=1`, porque cada uno ejecuta un único loop e hilo; esto no activa el GIL del proceso servidor. No se necesitan paquetes de pip.

## Comandos de la práctica

```bash
python3 udp/lab.py --demo --clients 100 --workers 6
python3 udp/lab.py --demo --clients 80000 --workers 6
python3 udp/lab.py --demo --clients 100000 --workers 6
python3 udp/lab.py --demo --clients 100000 --workers 8
python3 udp/lab.py --benchmark --clients 100000 --workers 6
python3 udp/lab.py --demo --demo-loss --clients 100 --workers 6
python3 udp/lab.py --demo --demo-text --clients 100 --workers 6
```

Cada comando ejecuta un caso y usa un directorio nuevo en `udp/resultados/`; `--out /ruta/nueva` permite elegir otro destino. Nunca se sobrescribe un caso. Ctrl+C detiene los contenedores del caso y conserva su diagnóstico incompleto. No se ejecutan automáticamente los demás comandos de la lista.

El perfil conserva N global, V=25, I=5 y cinco generadores; REQUEST global=32000/s, registro=2000/s, RETRY=100/s y ventanas globales de posición/registro=64. Los presupuestos se reparten entre G. El servidor usa CONTROL=2000/s, buffers solicitados de 256 KiB y cada cliente 64 KiB; el kernel determina los valores efectivos. RTO inicial=0,25 s, máximo=2 s, ocho envíos incluyendo el inicial y jitter=0,2. Deadline administrativo del laboratorio=600 s; no es un temporizador de silencio de la simulación.

Compose conserva cuota de seis CPU para S incluso con ocho workers, una CPU para cada G, memoria S=2 GiB/G=4 GiB y `nofile=65536`. El preflight y ResourceGuard verifican memoria y puertos, con reserva de 1 GiB; no se desactivan guardas ni se modifican sysctl globales. Los contenedores tienen IP propia en una red bridge sin publicar puertos del host; la certificación contrasta endpoints locales/observados y registra posibles traducciones NAT. Comparten máquina física y no equivalen a cinco PCs para medir capacidad.

Para una campaña explícita, sin demo:

```bash
python3 udp/benchmark.py --out /ruta/nueva/campana --clients 10000 --repeats 3
```

La campaña compara W6/W8 y mantiene recursos y carga constantes. Un nivel no estable impide escalar; los casos no ejecutados se distinguen de los fallidos.

## Demo y resultados

La TUI conserva el fondo nativo, títulos cian y resumen final estático en dos columnas. Muestra los últimos 8–12 eventos reales con GEN/grupo asignado/ID global, ACK únicos e iteración. La muestra rota con hasta dos clientes activos por G, concesión de 2 s y hasta dos colas de cierre; no introduce pausas en la simulación. Tras 2 s sin eventos nuevos se indica el silencio. El muestreo visual tiene presupuesto renovable de 12 eventos/s/G, ráfaga 64 y progreso de 1 Hz; stdout es no bloqueante y las escrituras respetan PIPE_BUF.

`--demo-text` y terminales sin TTY imprimen texto sin ANSI. `--benchmark` no crea el exportador visual. `--demo-loss` solo admite N≤100: omite el primer POSICION y el primer METRICAS del ID global 1, reutilizando el ARQ actual. Es una prueba de recuperación etiquetada, no un benchmark de capacidad.

`result.json` certifica N registros/inicios/métricas/confirmaciones/cierres, N×I iteraciones, N×I×(V−1) ACK únicos, N/V grupos y FIN de los cinco generadores, además de arquitectura, errores y exit codes. `metrics.json` calcula rendimiento y percentiles RTT a partir de esas muestras reales. Los resultados de demo llevan `performance_reference=false`.

Los archivos nuevos incluyen Compose/manifiesto/configuración, resultados S/G, recursos y logs. Demo añade `eventos.jsonl`, `observacion.json` y `resumen-detallado.txt`. El JSONL conserva su prefijo hasta 20000 tramas/8 MiB; alcanzar ese límite no congela la vista. Omisiones visuales, ACK resumidos y drops UDP se contabilizan por separado. Los códigos fuente de los cuatro entrypoints y de ambos paquetes se identifican por SHA-256 en cada caso.

## Cinco ordenadores independientes

El mismo manifiesto debe distribuirse a S y los cinco G; cada G usa un identificador distinto y únicamente su N local. No necesitan compartir archivos de resultados: `--completion-mode remote` obtiene el certificado por UDP. La dirección de S debe ser alcanzable desde cada generador y S debe poder responder a sus endpoints reales.

El laboratorio puede preparar el manifiesto sin ejecutar una simulación:

```bash
python3 udp/lab.py prepare --out /ruta/nueva/preparado --clients 10000 --workers 6 --observe
```

Para despliegue manual Linux, el servidor usa `server_parallel.py --manifest /ruta/manifest.json --workers 6 --host 0.0.0.0 --deadline 600`; cada generador usa `run_clients.py --manifest /ruta/manifest.json --generator-id g1 --host IP_SERVIDOR --completion-mode remote --timeout 600 --deadline 600`. Cambiar g1 por g2…g5, mantener el mismo manifiesto y ejecutar S con el intérprete free-threaded sin GIL. Añadir `--result /ruta/resultado.json --observe --export-samples` al generador para conservar muestras; el servidor admite `--result` y `--live-file`.

El protocolo y los criterios de cierre se detallan en [PROTOCOLO.md](PROTOCOLO.md). Las validaciones en contenedores comprueban corrección distribuida; no acreditan rendimiento de cinco máquinas físicas.
