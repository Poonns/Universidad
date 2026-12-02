# PR5 · E · Tuberías y filtros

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

En `tuberia/Filtros`, completad:

- **E1**: precios a partir del catálogo.
- **E2**: subtotal de las líneas con precio.
- **E3**: descuento de estudiante sobre el subtotal.
- **E4**: recargo de 50 céntimos si `paraLlevar` es verdadero.
- **E5**: composición ordenada; insertar envase entre descuento y resultado cuando `conEnvase` sea verdadero.

La validación, el ejecutor, el resultado y la confirmación posterior están dados. Cada filtro recibe y devuelve `Contexto`; no escribe en el repositorio ni llama al siguiente filtro. `Tuberia` transforma un rechazo de validación en un resultado que detiene el flujo; `ServicioTuberia` solo guarda y genera la comanda después del éxito completo.

## Arranque y experimento

```bash
java -jar target/cafeteria.jar
```

El pedido común debe dar 900. Repetidlo añadiendo `"paraLlevar":true` al objeto JSON: subtotal 1000, descuento 100, recargo 50 y total 950. Con un bocadillo y cinco frutas para llevar: subtotal 850, descuento 0 y total 900. Con cuatro cafés y un bocadillo para llevar: subtotal 950, descuento 0 y total 1000; el envase no activa el descuento.

La última traza se imprime al salir. Para un pedido válido debe contener validar, precios, subtotal, descuento, envase y resultado. Para cantidad 0, solo validar. Comprobad que el rechazo no dejó pedido ni comanda. Reiniciar limpia los datos en memoria.

Además de los casos comunes, la suite verifica una etapa intermedia que rechaza: las etapas posteriores no se ejecutan ni se producen efectos. No se pide ejecutar filtros en paralelo.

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
