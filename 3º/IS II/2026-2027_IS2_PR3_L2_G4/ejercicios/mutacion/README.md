# Mutación controlada de la regla de juego

La implementación original de este ejercicio respeta el contrato: hambre ≤ 80 y energía ≥ 20. `frontera` y `condiciones` son variantes artificiales para estudiar la sensibilidad de las pruebas. Se trata de mutación manual preparada; no necesitas instalar Pitest.

## Ejecutar desde la raíz de la mascota

En macOS/Linux:

```bash
./mvnw -f ejercicios/mutacion/pom.xml -Dvariante=original clean test
./mvnw -f ejercicios/mutacion/pom.xml -Dvariante=frontera clean test
./mvnw -f ejercicios/mutacion/pom.xml -Dvariante=condiciones clean test
```

En Windows PowerShell:

```powershell
.\mvnw.cmd -f ejercicios/mutacion/pom.xml -Dvariante=original clean test
.\mvnw.cmd -f ejercicios/mutacion/pom.xml -Dvariante=frontera clean test
.\mvnw.cmd -f ejercicios/mutacion/pom.xml -Dvariante=condiciones clean test
```

Cada variante se compila en una carpeta distinta bajo `ejercicios/mutacion/target/`. `clean` limpia únicamente la salida de la variante seleccionada. Los informes están en `target/NOMBRE_VARIANTE/surefire-reports/` dentro del ejercicio.

## Trabajo

1. Comprueba primero la original. Si sus tests fallan, revisa las expectativas antes de interpretar las variantes.
2. Ejecuta las variantes y registra si alguna prueba detecta el cambio. Si todos los casos pasan, la variante sobrevive a esa suite.
3. Consulta las implementaciones en `src/original/java/`, `src/frontera/java/` y `src/condiciones/java/`. Relaciona cada cambio con una regla del contrato.
4. Amplía `src/test/java/es/uv/is2/mutacion/ReglaJuegoTest.java` con casos justificados que detecten las variantes supervivientes.
5. Repite las tres ejecuciones. La original debe continuar pasando. En cada variante, un fallo de aserción que muestre una discrepancia con el contrato demuestra detección. Un error de compilación no demuestra lo mismo.

La suite y las implementaciones son propias de este ejercicio; los tests de `src/test` del proyecto principal no se ejecutan aquí.
