# Mi mascota · Proyecto inicial de PR2

Una mascota virtual con **ventana Swing, dibujo, barras y botones ya preparados**. El objetivo es aprender a colaborar con Git y GitHub completando cinco funciones pequeñas en Java.

**F1–F5 están pendientes**. La aplicación abre y sus botones indican `PENDIENTE DE IMPLEMENTAR`; no se entregan las soluciones. Las pruebas iniciales verifican la base, no la aceptación de las cinco funciones.

Este es el aspecto general de la aplicación:

![Ventana inicial de Mi mascota](docs/vista-inicial.png)

## Cómo funciona la aplicación

Luna (la mascota) empieza con **hambre 50, energía 50 y felicidad 50**, color miel y cero comidas. 

Menos hambre es mejor; energía y felicidad altas son mejores. 

Todos los niveles se limitan a 0–100 mediante `Mascota.ajustarEstado`, ya implementado. 

No pasa el tiempo automáticamente. 

Cerrar y volver a abrir reinicia los datos.

| Función y rama | Reglas que completar | Clases |
| --- | --- | --- |
| F1 · `feature/alimentar` | Hambre −20, energía +5, una comida más. Rechazar hambre 0. Añadir contador y condición de hambre ≤80 para jugar. | `ServicioAlimentacion`, `Mascota` |
| F2 · `feature/jugar` | Exigir `puedeJugar()`. Hambre +10, energía −20, felicidad +15. Añadir condición de energía ≥20. | `ServicioJuego`, `Mascota` |
| F3 · `feature/descansar` | Energía +30, hambre +5. Rechazar energía 100. Felicidad y comidas no cambian. | `ServicioDescanso` |
| F4 · `feature/aspecto` | Nombre de 1–20 caracteres tras quitar espacios extremos; color miel, coral o lavanda. Conservar niveles y comidas. | `ServicioAspecto`, `Mascota` |
| F5 · `feature/historial` | Listar, filtrar, resumir y vaciar eventos sin cambiar la mascota. | `ServicioHistorial`, `ResumenHistorial` |

## Prueba básica de funcionamiento cuando todo esté implementado

1. Alimentar → 30/55/50, una comida.
2. Jugar dos veces → 50/15/80. Un tercer intento se rechaza sin evento.
3. Descansar → 55/45/80. Renombrar Luna a Nube y cambiar de miel a coral.
4. Historial: seis eventos (una comida, dos juegos, un descanso, dos cambios de aspecto). Filtrar JUGAR muestra dos; el resumen sigue contando seis. Volver a seleccionar Todas.
5. Vaciar: cero eventos; mascota y comidas conservadas. Alimentar → 35/50/80 y dos comidas; aparece un único evento con número 7.

Conviene probar también energía 20/19 y hambre 80/81 para jugar. Los ensayos unitarios de servicios no registran eventos por sí solos; las pruebas de integración usan `ControladorMascota` o la ventana.

## Actualización docente para el ejercicio de rebase

Revisión de instrucciones: BASE INICIAL. El profesorado actualizará este apartado después de que cada integrante haya creado sus primeros commits locales.

Actualizado por Rocío (20 octubre).
