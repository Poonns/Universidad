# Protocolo UDP de RAC

Contrato de `core/protocol.py` y de la implementación actual. El flujo es REGISTRO → esperar N registros → INICIO → I iteraciones POSICION/ACK → METRICAS → comprobación y cierre. El transporte es UDP con ARQ, no TCP; no hay una barrera global entre iteraciones. La ejecución se describe en [ARQUITECTURA.md](ARQUITECTURA.md).

## Formato e identidad

Cada datagrama contiene exactamente un objeto JSON UTF-8, versión 1, máximo 8192 bytes:

```json
{"version":1,"sesion":"run-001","tipo":"ACK","origen":2,"grupo":1,"datos":{"destino":1,"iteracion":3}}
```

`sesion` identifica la simulación y `instancia` distingue cada arranque del servidor. Los identificadores admiten 1–64 caracteres ASCII alfanuméricos, guion y guion bajo. Cada generador dispone de ID, nonce de control, secuencia y SHA-256 del manifiesto; cada cliente tiene un token de registro estable.

N/V/I son positivos y N es múltiplo de V. V incluye al propio cliente; cada operación espera V−1 vecinos. El servidor asigna IDs según el orden real de registro y grupo `1 + (ID−1)//V`, sin afinidad por generador. El cliente acepta identidad y grupo solo al recibir REGISTRO_ACK válido. La telemetría utiliza ese grupo asignado, sin reconstruirlo por su cuenta.

Se rechazan datagramas truncados, JSON inválido, versión/tipo desconocidos, números no finitos y tipos incorrectos, incluido bool como entero. La validación de estado exige sesión, endpoint, identidad, grupo, destino, instancia e iteración correctos.

## Registro e inicio

| Mensaje | Datos y garantía |
|---|---|
| GENERADOR_HOLA / GENERADOR_HOLA_ACK | ID G, nonce, secuencia, SHA del manifiesto y N/V/I/N local; respuesta con instancia y endpoint observado. |
| REGISTRO | Token, generador, N global, V e I; origen/grupo cero. |
| REGISTRO_ACK | ID y grupo asignados, N/V/I, token e instancia. |
| INICIO / INICIO_ACK | Destino/token/instancia y confirmación del cliente registrado. |

El manifiesto valida IDs G únicos, suma exacta de N locales y coherencia de parámetros/presupuestos. Cada G crea solo N local, pero solicita registro usando N global. `(generador, token)` identifica una solicitud idempotente: repetirla conserva el ID y endpoint, sin consumir otro cupo.

Solo worker 0 recibe inicialmente. Con todos los registros, publica rutas inmutables y espera readiness de todos los workers antes de INICIO. Después, cualquier worker puede contestar registros repetidos con la misma identidad. Los receptores conservan la autorización del envío real de INICIO por cliente; los avisos de control retrasados se tratan mediante la cuarentena acotada existente. Un INICIO que adelanta a REGISTRO_ACK se retiene hasta validar la identidad.

## Una iteración

1. El cliente obtiene admisión y envía POSICION al servidor, con iteración y tres coordenadas finitas.
2. El servidor reenvía a sus V−1 vecinos del mismo grupo.
3. Cada vecino responde ACK al servidor, indicando destino e iteración.
4. El servidor reenvía el ACK al origen. No hay ACK directo entre clientes.
5. El cliente completa la operación al reunir exactamente los V−1 ACK únicos y mide RTT desde el envío inicial hasta el último ACK necesario.

El estado se conserva por operación y vecino. Un ACK duplicado o de otra iteración no incrementa el progreso de la operación actual. Una POSICION duplicada coherente recibe otro ACK, sin volver a contabilizar posición o latencia; una contradicción se rechaza. Con V=1 se envía la posición y se completa sin esperar vecinos inexistentes.

## ARQ y carga

Las confirmaciones se recuperan con retransmisiones limitadas, backoff exponencial y jitter. Las retransmisiones POSICION incluyen `pendientes` cuando se conocen los ACK recibidos, por lo que solo se reenvía a los vecinos que faltan. Un ACK parcial no reinicia indefinidamente el RTO ni permite saltarse el límite de intentos.

REQUEST y las ventanas limitan las operaciones ofrecidas; los reintentos consumen también REQUEST y el subpresupuesto RETRY. Un ACK que completa la operación mientras se espera admisión cancela el envío obsoleto. Los vecinos siguen respondiendo a posiciones tardías mientras se coordina la finalización.

El perfil del laboratorio conserva RTO inicial 250 ms, máximo 2 s, ocho envíos incluyendo el inicial y jitter 0,2. Agotar los intentos o el deadline administrativo produce una ejecución incompleta; ARQ no garantiza entrega si las pérdidas persisten indefinidamente.

## Métricas, grupos y cierre global

| Mensaje | Datos y garantía |
|---|---|
| METRICAS | Media RTT, I completadas y número exacto de ACK únicos. |
| METRICAS_ACK | Confirmación explícita con destino/token/instancia. |
| GRUPO_FIN / GRUPO_FIN_ACK | Cierre fiable después de las métricas e inicios de todos los miembros del grupo. |
| ESTADO_RUN / ESTADO_RUN_ACK | Consulta por G, nonce, secuencia, SHA e instancia; certificado cuando la simulación está completa. |
| GENERADOR_FIN / GENERADOR_FIN_ACK | Confirmación de fin de cada G después de validar el certificado y cerrar sus endpoints. |

Las métricas se retransmiten hasta recibir METRICAS_ACK. El servidor conserva una media por cliente: un duplicado igual recibe confirmación y uno contradictorio se rechaza. No acepta métricas que declaren iteraciones o ACK únicos incompletos.

**GRUPO_FIN nunca sustituye a METRICAS_ACK.** Si el cierre de grupo se adelanta, el cliente lo recuerda y retiene GRUPO_FIN_ACK hasta confirmar sus métricas; así el servidor sigue disponible para recuperar una confirmación perdida. El cierre de grupo y su ACK también son idempotentes y recuperables.

El certificado incluye sesión, instancia, SHA del manifiesto, N/V/I, éxito, N registros/inicios/métricas/cierres, N×I operaciones y N/V grupos completos. Cada generador lo valida antes de cerrar sus clientes y enviar FIN. El servidor exige FIN de los cinco G y conserva la retención terminal existente para contestar controles repetidos; el mero paso del tiempo no demuestra éxito.

No se necesita que los generadores lean un JSON local del servidor: el certificado viaja por el mismo servicio UDP. Los JSON locales permiten análisis y certificación del laboratorio.

## Integridad y errores

La validación exige todos los registros, inicios, iteraciones, ACK únicos, métricas confirmadas, grupos y generadores finalizados. También comprueba configuración, identidad/instancia, arquitectura multihilo, cierres de endpoints, exit codes y ausencia de errores de protocolo/socket/fallos.

Un resultado recuperado por ARQ puede ser correcto y sus reintentos se informan. Un timeout no demuestra por sí solo pérdida física; puede corresponder a planificación o respuesta tardía. Drops del kernel, duplicados, omisiones visuales y ACK resumidos son conceptos separados.

Si falta un cliente, una métrica o una confirmación permanente, S/G exportan contadores y diagnósticos de IDs pendientes. Los estados running/finalizing/incomplete/cancelled y las ejecuciones abortadas no se presentan como referencias válidas de rendimiento. Los informes se escriben mediante temporal y reemplazo atómico.
