package es.uv.is2.mascota;

import java.util.Objects;

/** Ya implementado. El panel usa este punto común; los servicios NO registran eventos. */
public class ControladorMascota {
    private final Mascota mascota;
    private final RegistroAcciones registro;
    public ControladorMascota(Mascota mascota, RegistroAcciones registro) {
        this.mascota = Objects.requireNonNull(mascota); this.registro = Objects.requireNonNull(registro);
    }
    public void ejecutar(Accion accion, Runnable operacion) {
        Objects.requireNonNull(accion); Objects.requireNonNull(operacion);
        operacion.run(); // Si falla o está pendiente, no se registra una acción realizada.
        registro.registrar(accion, mascota);
    }
}
