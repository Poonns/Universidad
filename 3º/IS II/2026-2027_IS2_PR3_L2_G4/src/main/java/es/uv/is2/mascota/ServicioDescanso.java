package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioDescanso {
    private final Mascota mascota;

    public ServicioDescanso(Mascota mascota) {
        this.mascota = Objects.requireNonNull(mascota);
    }

    public void descansar() {
        if (mascota.getEnergia() == 100) {
            throw new IllegalArgumentException("La mascota ya tiene toda la energía.");
        }
        mascota.ajustarEstado(5, 0, 0);
        mascota.ajustarEstado(0, 30, 0);
    }
}
