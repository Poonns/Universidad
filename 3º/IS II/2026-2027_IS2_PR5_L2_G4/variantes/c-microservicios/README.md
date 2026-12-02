# PR5 · C · Dos microservicios

Completa los TODO de esta hoja. Esta variante es independiente de las otras cuatro: no esperes a sus resultados.

## Entorno y pruebas

Abrir esta carpeta en VS Code con Extension Pack for Java. Seleccionar **JDK 21** y comprobar `java -version`, `javac -version` y la versión de Java indicada por Maven. Se proporciona Maven Wrapper 3.3.4, que utiliza Maven 3.9.9; no hay que instalar Maven. La primera compilación necesita conexión a Internet para descargar dependencias.

macOS/Linux, desde esta carpeta:

```bash
chmod +x mvnw
./mvnw clean verify
./mvnw -Paceptacion clean verify
```

Windows PowerShell:

```powershell
.\mvnw.cmd clean verify
.\mvnw.cmd -Paceptacion clean verify
```

La primera orden comprueba el entorno y genera los JAR: no demuestra que la conversión esté terminada. La segunda activa las pruebas de aceptación, que inicialmente fallan por las tareas pendientes. No borréis pruebas ni cambiéis sus expectativas; después de resolver los TODO, ambas órdenes deben terminar con `BUILD SUCCESS`. Los informes están en `target/surefire-reports/` (en C, dentro de cada servicio). 

Los JAR usan `target/lib/`: conservad esa carpeta junto al JAR. Las órdenes `java -jar` son iguales en PowerShell y macOS/Linux. Detened servidores con Ctrl+C, y consolas con `salir`. Las pruebas HTTP eligen puertos libres automáticamente; los puertos indicados abajo son los de las demostraciones manuales.

## Trabajo pendiente

- **C1**, `pedidos/.../aplicacion/CoordinadorPedidos.registrar`: validar, guardar un `Registro` con pedido confirmado y entrega PENDIENTE, e intentar enviarlo. Si cocina no está disponible, conservar y devolver el pedido pendiente.
- **C2**, `CoordinadorPedidos.enviar`: buscar el pedido, entregar la comanda con su ID estable y marcar ENVIADA solo tras éxito. Reenviar no crea otro pedido.
- **C3**, `cocina/.../aplicacion/ServicioCocina.recibir`: comprobar ID de ruta y contenido; devolver 201 para nueva, 200 para repetición idéntica, 409 para conflicto sin sobrescribir.

Los dos proyectos se construyen de forma independiente: `pedidos/` y `cocina/` tienen sus propios POM y Wrapper. El POM raíz solo permite construir ambos de una vez. No comparten un módulo de implementación ni sus ficheros de datos. Los almacenes y el transporte están implementados; el estado del pedido y de su entrega se guarda en una única sustitución atómica del fichero de pedidos.

Para ejecutar las pruebas de ambos servicios aunque uno falle al principio:

```bash
./mvnw -fae -Paceptacion clean verify
```

En PowerShell, sustituid `./mvnw` por `.\mvnw.cmd`. No confundáis la suite de entorno verde con la aceptación.

## Arranque y experimento

Desde la raíz de esta variante, en tres terminales:

```bash
java -jar cocina/target/cocina.jar 18083 datos/cocina.json
java -jar pedidos/target/cafeteria.jar servidor 18082 http://127.0.0.1:18083 datos/pedidos.json
java -jar pedidos/target/cafeteria.jar cliente http://127.0.0.1:18082
```

Tras comprobar un pedido válido, detened solo cocina. Cread otro pedido desde el cliente: se debe devolver 201 y entrega PENDIENTE; conservad su ID. Consultadlo mientras cocina sigue caída. Reiniciad cocina con el mismo comando y, en la consola cliente, ejecutad:

```text
enviar ID_PENDIENTE
enviar ID_PENDIENTE
comandas
```

Debe existir una sola comanda para ese ID. Reiniciad cocina de nuevo y comprobad que la conserva. Para reiniciar pedidos, usad el mismo fichero: también conserva pedidos pendientes. El cliente `comandas` consulta cocina, de modo que esa operación puede fallar mientras cocina esté caída aunque el registro y consulta de pedidos sigan disponibles.

Los endpoints de pedidos son los de B más `POST /pedidos/{id}/enviar` (200, 503 o 404). Cocina ofrece `PUT /comandas/{idPedido}` y `GET /comandas`; ambos servicios tienen `/salud`. El cuerpo de una comanda es `{"idPedido":"ID","lineas":[{"codigo":"CAFE","cantidad":2}]}`. La respuesta de reenvío satisfactorio contiene `pedido`, `entrega` y `avisos`.

Para datos limpios, detened los servicios y elegid dos rutas nuevas, una por servicio. No uséis una misma ruta ni dos escritores por almacén. El sistema no garantiza entrega automática, almacenamiento replicado o disponibilidad del servicio de pedidos si falla su propio disco. Si cocina recibe pero se pierde su respuesta, el reenvío usa el mismo ID: la deduplicación evita una segunda comanda.

## Datos de ejemplo

Pegad cada orden en la consola de la aplicación, una línea cada vez (no en la terminal del sistema):

```text
{"tipo":"ESTUDIANTE","lineas":[{"codigo":"CAFE","cantidad":2},{"codigo":"BOCADILLO","cantidad":2}]}
ver ID_DEVUELTO
comandas
salir
```

Sustituid `ID_DEVUELTO` por el `id` que aparece en `pedido`. El subtotal es 1000, el descuento 100 y el total 900 céntimos. Para una solicitud rechazada, probad cantidad 0. La respuesta tiene la forma `{"pedido":{...},"entrega":"...","avisos":[]}`. `GET /pedidos/{id}`, cuando existe HTTP, devuelve esa misma envoltura.

El catálogo tiene CAFE=150, BOCADILLO=350 y FRUTA=100 céntimos; tipo NORMAL o ESTUDIANTE. El servidor o caso de uso determina precios y descuento. No hay pagos reales, autenticación ni gestión de existencias.
