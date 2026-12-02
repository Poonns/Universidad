package es.uv.is2.mascota;

/** Contadores de todos los eventos actuales, independientes del filtro de la vista. */
public record ResumenHistorial(int total, int comidas, int juegos, int descansos, int cambiosAspecto) {
    @Override public String toString() {
        return "Total: " + total + " | Comidas: " + comidas + " | Juegos: " + juegos
            + " | Descansos: " + descansos + " | Aspecto: " + cambiosAspecto;
    }
}
