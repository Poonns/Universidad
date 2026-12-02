package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioAlimentacion {
    private final Mascota mascota;

    public ServicioAlimentacion(Mascota mascota) {
        this.mascota = Objects.requireNonNull(mascota);
    }

    public void alimentar() {
        if (mascota.getHambre() == 0) {
            throw new IllegalArgumentException("La mascota no tiene hambre.");
        }
        mascota.ajustarEstado(-20, 5, 0);
        mascota.registrarComida();
    }
}
