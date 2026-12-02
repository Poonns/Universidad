# PR5 · D · Eventos locales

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

- **D1**, `aplicacion/ServicioEventos.registrar`: validar y guardar antes de publicar `PedidoConfirmado`; recoger los fallos que devuelve el publicador e informar de efectos pendientes. El caso de uso solo depende de `Publicador`, no de consumidores concretos.
- **D2**, `Composicion`: conectar comandas, estadísticas y avisos mediante suscripciones.
- **D3**, `eventos/Consumidores.Avisos.aceptar`: completar el nuevo consumidor para registrar un mensaje con ID y total. Comandas y estadísticas ya están dados; el nuevo aviso no requiere modificar el caso de uso.

`BusLocal` se proporciona terminado: es síncrono, recorre todos los consumidores y aísla sus excepciones. El evento transporta un pedido inmutable; su lista de líneas tampoco es modificable. La incorporación de avisos debe conservar intacto el caso de uso. La suite demuestra además que se puede añadir una cuarta suscripción sin modificarlo.

## Arranque y experimento

```bash
java -jar target/cafeteria.jar
java -jar target/cafeteria.jar --fallar-comandas
```

Ejecutad cada modo por separado. En el segundo, cread el pedido de ejemplo, consultadlo y pedid `comandas`. Al escribir `salir`, la aplicación muestra estadísticas, avisos y fallos, identificados por pedido y consumidor. El total estadístico debe ser 900 y el aviso debe existir aunque no se haya creado la comanda.

El resultado del alta indica EFECTOS_COMPLETADOS o EFECTOS_PENDIENTES. La consulta posterior recupera el pedido; no recalcula ni reintenta efectos. Para conocer sus fallos se consulta el registro del bus mostrado al salir. Los datos y ese registro son locales a la ejecución y desaparecen al cerrar.

No hay ejecución asíncrona, cola persistente ni entrega automática posterior. Un consumidor lento retrasa la publicación; detener el proceso después de guardar y antes de publicar puede perder efectos. Explicad estas limitaciones en el ADR.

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
