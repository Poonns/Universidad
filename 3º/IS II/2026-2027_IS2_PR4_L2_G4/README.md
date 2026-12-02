# PR4 · Calidad de la mascota con SonarQube

# Mi mascota · PR4: calidad con SonarQube

Proyecto de Ingeniería del Software II, curso 2026–27. Continuación de la mascota de PR2 y PR3: alimentación, juego, descanso, personalización e historial. Esta copia parte de los defectos conocidos de PR3 corregidos e incluye 31 pruebas de regresión y comportamiento. Es el punto de partida común para analizar y mejorar calidad; la suite no demuestra ausencia de otros defectos.

## Abrir en VS Code

Abrir esta carpeta completa, con `pom.xml`, `src`, `.mvn` y `.vscode`. Instalar **Extension Pack for Java**, seleccionar JDK 21 y abrir una terminal integrada. Maven Wrapper descarga Maven 3.9.9. No hace falta instalar Maven ni convertir el proyecto.

| Herramienta | Versión fijada |
| --- | --- |
| JDK para el laboratorio | 21; bytecode de la mascota compatible con Java 17 |
| Maven | 3.9.9 mediante Wrapper 3.3.4 |
| JUnit Jupiter | 5.11.4 |
| Maven Surefire | 3.5.2 |
| JaCoCo | 0.8.14 |
| SonarScanner para Maven | 5.8.0.7211 |
| SonarQube Community Build | 26.10.0.133078, instalación local separada |

La extensión **SonarQube for IDE** se recomienda como apoyo opcional al editar. Los resultados exigidos se obtienen con Maven y el servidor.

## Compilar y probar

Windows PowerShell:

```powershell
.\mvnw.cmd -version
.\mvnw.cmd clean verify
java -jar target/mascota-1.0.0.jar
```

macOS/Linux:

```bash
chmod +x mvnw
./mvnw -version
./mvnw clean verify
java -jar target/mascota-1.0.0.jar
```

Resultado inicial: 31 pruebas, cero fallos, errores y omisiones. `verify` genera `target/site/jacoco/index.html` para consulta y `target/site/jacoco/jacoco.xml` para importación en SonarQube. El código de producción está en `src/main/java`; las pruebas están en `src/test/java`. La cobertura incluye la interfaz y la consola, además de los servicios; no hay exclusiones añadidas.

## Analizar

Seguir la instalación del enunciado: servidor en `http://localhost:9000`, proyecto local `is2-pr4-mascota` y un Project Analysis Token cargado en la variable de entorno `SONAR_TOKEN`. Nunca guardar el token en archivos del proyecto. Se necesita conexión a Internet para descargar las dependencias que todavía no estén en caché.

```powershell
# Windows PowerShell: analisis inicial
.\mvnw.cmd clean verify sonar:sonar
# Transicion a la nueva version, sin cambiar codigo ni borrar target
.\mvnw.cmd sonar:sonar "-Dsonar.projectVersion=1.1.0"
# Analisis posteriores a las mejoras
.\mvnw.cmd clean verify sonar:sonar "-Dsonar.projectVersion=1.1.0"
```

```bash
# macOS/Linux: analisis inicial
./mvnw clean verify sonar:sonar
# Transicion a la nueva version
./mvnw sonar:sonar -Dsonar.projectVersion=1.1.0
# Analisis posteriores a las mejoras
./mvnw clean verify sonar:sonar -Dsonar.projectVersion=1.1.0
```

El proyecto usa la definición de código nuevo **Previous version**. El análisis de transición inicia la versión 1.1.0; los siguientes conservan ese valor. Se selecciona el perfil Java **Sonar way comprehensive** en Project Settings > Quality Profiles y se mantiene el gate **Sonar way**. No se utiliza el perfil predeterminado Sonar way core. Esperar el procesamiento del servidor antes de capturar resultados. Solo el equipo que aloja SonarQube publica los análisis del grupo, sobre `main` actualizado.

## Contratos que se deben preservar

- Los niveles de hambre, energía y felicidad permanecen entre 0 y 100.
- Se puede jugar con hambre hasta 80 y energía desde 20, ambos límites incluidos.
- Un nombre válido tiene entre 1 y 20 caracteres después de quitar espacios de los extremos; `null`, vacío y solo espacios se rechazan.
- Una acción rechazada no cambia el estado ni genera un evento.
- El historial guarda el estado posterior a cada acción realizada.
- Los filtros conservan el orden y el resumen considera todos los eventos actuales.



