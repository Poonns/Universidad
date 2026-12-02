# PR5 · Base funcional acoplada

Punto de partida de las cinco conversiones. `Monolito` concentra validación, cálculo, almacenamiento y comandas. La consola y los tipos de datos se proporcionan aparte para reducir el trabajo mecánico. Recorred un pedido en el código antes de abrir la variante asignada.

JDK 21, VS Code y Maven Wrapper. Desde esta carpeta:

```bash
chmod +x mvnw
./mvnw clean verify
java -jar target/cafeteria.jar
```

En Windows, `.\mvnw.cmd clean verify`. La base ejecuta **10 pruebas** por defecto: entorno y nueve métodos de aceptación, que incluyen T1–T6 y casos adicionales. Deben pasar desde el inicio. Los JAR necesitan `target/lib/`. No confundir la base funcional con las variantes de conversión incompletas.

Los datos residen en memoria y se eliminan al salir. No copiéis `target/` a Git.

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
