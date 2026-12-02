package es.uv.is2.mascota;

import java.util.Objects;

public class ServicioDescanso {
    private final Mascota mascota;
    public ServicioDescanso(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
    /** F3: rechazar energia == 100; energia +30, hambre +5. Felicidad no cambia.
     * Rechazo: IllegalArgumentException; validar todo antes de modificar el modelo. */
    public void descansar() { 
        if (mascota.getEnergia() == 100) 
            throw new IllegalArgumentException("No se puede descansar con energia al maximo");
        else 
            this.mascota.ajustarEstado(5, 30, 0);
    }
}

