package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioAspecto {
    private final Mascota mascota;

    public ServicioAspecto(Mascota mascota) {
        this.mascota = Objects.requireNonNull(mascota);
    }

    public void renombrar(String nombre) {
        mascota.cambiarNombre(nombre);
    }

    public void cambiarColor(ColorMascota color) {
        mascota.cambiarColor(color);
    }
}
