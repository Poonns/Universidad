# Caja blanca · Regla de juego

Este fragmento es independiente del código de la mascota. Permite estudiar recorridos, decisiones y condiciones en un método corto.

**Contrato:** devuelve `true` únicamente cuando hambre es menor o igual que 80 y energía es mayor o igual que 20. Para este ejercicio, ambas entradas son enteros entre 0 y 100.

1. Antes de ejecutar, prepara las cuatro combinaciones lógicas según el contrato.
2. Traza el código proporcionado y registra qué devuelve realmente.
3. Compara valores esperados, recorridos y resultados observados. ¿Bastan una decisión verdadera y otra falsa para descubrir cualquier incumplimiento?
4. Identifica un caso que refute el comportamiento del fragmento, si lo hay.
5. Explica el cortocircuito del operador utilizado: distingue el valor calculado en las variables de una condición evaluada dentro del `if`.

Desde la raíz del proyecto:

```text
java ejercicios/caja-blanca/ReglaJuego.java 50 50
java ejercicios/caja-blanca/ReglaJuego.java 81 19
java ejercicios/caja-blanca/ReglaJuego.java 81 50
java ejercicios/caja-blanca/ReglaJuego.java 50 19
```

No copies el fragmento sobre `Mascota.java`. Conserva los resultados antes de corregir este ejercicio.
