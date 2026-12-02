package es.uv.is2.mascota;

/** Fotografía inmutable posterior a la acción, sin referencias al modelo mutable. */
public record Evento(int numero, Accion accion, String nombre, ColorMascota color,
                     int hambre, int energia, int felicidad) {
    @Override public String toString() {
        return "#" + numero + " · " + accion + " · " + nombre + " · " + color
            + " | H " + hambre + " / E " + energia + " / F " + felicidad;
    }
}
