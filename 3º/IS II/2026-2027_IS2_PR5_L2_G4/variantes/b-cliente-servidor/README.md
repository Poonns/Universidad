# PR5 · B · Cliente-servidor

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

- **B1**, `transporte/ServidorPedidos.alta`: leer JSON con `Json.solicitud`, llamar a `Cafeteria.registrar` y responder 201.
- **B2**, `ServidorPedidos.consulta`: consultar y devolver 200. El manejador exterior ya traduce `IllegalArgumentException` a 400 y `NoSuchElementException` a 404.
- **B3**, `ClientePedidos.interpretar`: distinguir rechazo, ausencia y fallo del servidor; devolver el cuerpo en caso de éxito. El cliente ya limita la espera a 2 segundos y trata los errores de transporte como `NoDisponible`.

Las reglas y almacenamiento del servidor están dados: el trabajo es establecer la frontera remota y conservar el contrato. No copiéis el cálculo de descuentos al cliente. `POST /pedidos` recibe el JSON de ejemplo; `GET /pedidos/{id}` consulta; `GET /comandas` sirve para observar el experimento; `GET /salud` comprueba arranque.

## Arranque y experimento

Terminal del servidor:

```bash
java -jar target/cafeteria.jar servidor 18081
```

En otras dos terminales, desde esta misma carpeta:

```bash
java -jar target/cafeteria.jar cliente http://127.0.0.1:18081
```

Cread el pedido desde un cliente y consultad su ID desde el otro. Cerrad el primero y volved a consultar desde el segundo. Detened el servidor con Ctrl+C y repetid la consulta: el cliente debe informar de falta de comunicación y recuperar el control en un máximo aproximado de 2 segundos, o antes si la conexión es rechazada inmediatamente.

El servidor guarda los datos en memoria; detenerlo los elimina. No hay reintento automático de altas: un resultado desconocido no implica que el pedido no se haya creado. Las pruebas también ejercitan JSON inválido, precios manipulados y un servidor que acepta la conexión pero tarda en responder.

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
