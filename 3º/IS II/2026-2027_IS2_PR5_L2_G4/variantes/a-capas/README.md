# PR5 · A · Capas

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

- **A1**, `dominio/Reglas.calcular`: extraer el cálculo del `Monolito` de `../../base/`. La validación y los tipos inmutables ya se proporcionan.
- **A2**, `aplicacion/ServicioPedidos.registrar`: coordinar validación/cálculo, almacenamiento y comanda, sin introducir dependencias de fichero en el dominio.
- **A3**, `ServicioPedidos.consultar`: recuperar por ID mediante `Repositorio`; usar `NoSuchElementException` si no existe.

Se proporcionan el contrato `Repositorio`, los adaptadores en memoria/fichero y la selección del adaptador en `Main`.

La consola no accede directamente a los adaptadores.

## Arranque y experimento

```bash
java -jar target/cafeteria.jar
java -jar target/cafeteria.jar datos/pedidos.json
```

La primera orden usa memoria; la segunda, fichero. Ejecutadlas por separado. En fichero, cread el pedido de ejemplo, anotad el ID, salid y repetid el arranque con el mismo archivo. La consulta debe mantener total 900. Las comandas de esta variante son efectos en memoria y no se regeneran al consultar.

`CapasAceptacionTest` comprueba persistencia, ausencia de escrituras ante rechazo, equivalencia entre adaptadores y dependencias de bytecode con `jdeps`, incluido en JDK 21. Como prueba de rotura, añadid temporalmente a una clase del paquete dominio una referencia a `RepositorioFichero`, ejecutad la prueba y retiradla antes de entregar.

Para empezar con datos nuevos, con la aplicación detenida, elegid una ruta de fichero diferente. Nunca ejecutéis dos instancias que escriban el mismo fichero: el adaptador es de un único escritor.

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
