package es.uv.is2.mascota;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

public class ServicioHistorial {
    private final RegistroAcciones registro;

    public ServicioHistorial(RegistroAcciones registro) {
        this.registro = Objects.requireNonNull(registro);
    }

    public List<Evento> listar(Accion filtro) {
        List<Evento> resultado = new ArrayList<>();
        for (Evento evento : registro.eventos()) {
            if (filtro == null || evento.accion() == filtro) {
                resultado.add(evento);
            }
        }
        return List.copyOf(resultado);
    }

    public ResumenHistorial resumen() {
        int comidas = 0;
        int juegos = 0;
        int descansos = 0;
        int cambiosAspecto = 0;
        List<Evento> eventos = registro.eventos();

        for (Evento evento : eventos) {
            switch (evento.accion()) {
                case ALIMENTAR -> comidas++;
                case JUGAR -> juegos++;
                case DESCANSAR -> descansos++;
                case RENOMBRAR, CAMBIAR_COLOR -> cambiosAspecto++;
            }
        }
        return new ResumenHistorial(
            eventos.size(), comidas, juegos, descansos, cambiosAspecto
        );
    }

    public void vaciar() {
        registro.vaciar();
    }
}
