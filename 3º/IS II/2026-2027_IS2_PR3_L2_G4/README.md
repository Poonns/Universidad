# PR3 · Pruebas y depuración de la mascota

Proyecto de laboratorio de Ingeniería del Software II, curso 2026–2027. Sigue los ocho apartados del enunciado de PR3. Las funcionalidades están implementadas; vuestro trabajo consiste en investigar su comportamiento con las técnicas del tema 5.

## Preparación anterior a la sesión

Abre **esta carpeta**, la que contiene `pom.xml`, en VS Code. Utiliza Java 17 o posterior y el entorno de PR2. Desde esta carpeta ejecuta:

| Sistema | Construir y ejecutar las pruebas iniciales |
| --- | --- |
| macOS/Linux | `./mvnw package` |
| Windows PowerShell | `.\mvnw.cmd package` |

En macOS/Linux, si el ZIP ha perdido el permiso de ejecución del script: `chmod u+x mvnw`.

El resultado inicial esperado es `BUILD SUCCESS` con cuatro pruebas. Ese resultado solo describe los casos que incluye la suite. En el ZIP docente de distribución también se incluye el JAR inicial para ejecutar los primeros casos sin esperar a una nueva compilación. Si descargas el código desde Git, la construcción anterior genera ese JAR.

