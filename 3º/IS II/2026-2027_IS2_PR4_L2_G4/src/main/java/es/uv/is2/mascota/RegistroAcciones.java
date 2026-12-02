package es.uv.is2.mascota;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

/** Infraestructura dada para que F1–F4 puedan trabajar sin esperar a F5. */
public class RegistroAcciones {
    private final List<Evento> eventos = new ArrayList<>();
    private int siguiente = 1;
    public void registrar(Accion accion, Mascota mascota) {
        Objects.requireNonNull(accion); Objects.requireNonNull(mascota);
        eventos.add(new Evento(siguiente++, accion, mascota.getNombre(), mascota.getColor(),
                mascota.getHambre(), mascota.getEnergia(), mascota.getFelicidad()));
    }
    public List<Evento> eventos() { return List.copyOf(eventos); }
    /** No reinicia la numeración; los identificadores no se reutilizan en la sesión. */
    public void vaciar() { eventos.clear(); }
}
