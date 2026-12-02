package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioJuego {
    private final Mascota mascota;

    public ServicioJuego(Mascota mascota) {
        this.mascota = Objects.requireNonNull(mascota);
    }

    public void jugar() {
        if (!mascota.puedeJugar()) {
            throw new IllegalArgumentException(
                "Para jugar necesita hambre de 80 o menos y energía de 20 o más."
            );
        }
        mascota.ajustarEstado(10, -20, 15);
    }
}
