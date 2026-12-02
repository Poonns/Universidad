package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioAspecto {
    private final Mascota mascota;
    public ServicioAspecto(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
    /** F4: delegar en Mascota.cambiarNombre. No cambiar estadísticas ni contador. */
    public void renombrar(String nombre) { mascota.cambiarNombre(nombre); }
    /** F4: delegar en Mascota.cambiarColor. No cambiar estadísticas ni contador. */
    public void cambiarColor(ColorMascota color) { mascota.cambiarColor(color); }
}
