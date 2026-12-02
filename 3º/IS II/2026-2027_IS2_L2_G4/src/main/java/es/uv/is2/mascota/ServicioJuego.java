package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioJuego {
    private final Mascota mascota;
    public ServicioJuego(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
    /** F2: consultar puedeJugar(); si no, rechazar sin cambios. Hambre +10, energia -20, felicidad +15.
     * Rechazo: IllegalArgumentException; validar todo antes de modificar el modelo. */
    public void jugar() { 
        if(!this.mascota.puedeJugar())
            throw new IllegalArgumentException("La mascota no puede jugar.");
        this.mascota.ajustarEstado(10, -20, 15);
    }
}
