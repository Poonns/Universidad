package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioAlimentacion {
    private final Mascota mascota;
    public ServicioAlimentacion(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
    /** F1: rechazar hambre == 0; hambre -20, energia +5; incrementar comidas una vez. Felicidad no cambia.
     * Rechazo: IllegalArgumentException; validar todo antes de modificar el modelo. */
    public void alimentar() { 
        if (mascota.getHambre() == 0) {
            throw new IllegalArgumentException("La mascota no tiene hambre.");
        }
        mascota.ajustarEstado(-20, 5, 0);
        mascota.incrementarComidas();
    }
}