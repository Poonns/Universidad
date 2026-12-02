
package es.uv.is2.mascota;

import java.util.List;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class HistorialCalidadTest {

    @Test
    void filtrarEventosPorAccionYListarTodos() {
        Mascota mascota = new Mascota("Nube");
        RegistroAcciones registro = new RegistroAcciones();
        ServicioHistorial historial = new ServicioHistorial(registro);

        registro.registrar(Accion.ALIMENTAR, mascota);
        registro.registrar(Accion.JUGAR, mascota);
        registro.registrar(Accion.DESCANSAR, mascota);
        registro.registrar(Accion.RENOMBRAR, mascota);
        registro.registrar(Accion.CAMBIAR_COLOR, mascota);
        registro.registrar(Accion.JUGAR, mascota);

        List<Integer> numerosJugar = historial.listar(Accion.JUGAR)
            .stream()
            .map(Evento::numero)
            .toList();

        List<Integer> numerosTodos = historial.listar(null)
            .stream()
            .map(Evento::numero)
            .toList();

        assertEquals(List.of(2, 6), numerosJugar);
        assertEquals(List.of(1, 2, 3, 4, 5, 6), numerosTodos);
    }

    @Test
    void vaciarHistorialConservaEstadoYNumeracion() {
        Mascota mascota = new Mascota("Nube");
        RegistroAcciones registro = new RegistroAcciones();
        ServicioHistorial historial = new ServicioHistorial(registro);

        registro.registrar(Accion.ALIMENTAR, mascota);
        registro.registrar(Accion.JUGAR, mascota);
        registro.registrar(Accion.DESCANSAR, mascota);
        registro.registrar(Accion.RENOMBRAR, mascota);
        registro.registrar(Accion.CAMBIAR_COLOR, mascota);
        registro.registrar(Accion.JUGAR, mascota);

        String nombre = mascota.getNombre();
        int hambre = mascota.getHambre();
        int energia = mascota.getEnergia();
        int felicidad = mascota.getFelicidad();

        historial.vaciar();

        assertTrue(historial.listar(null).isEmpty());

        assertAll(
            () -> assertEquals(nombre, mascota.getNombre()),
            () -> assertEquals(hambre, mascota.getHambre()),
            () -> assertEquals(energia, mascota.getEnergia()),
            () -> assertEquals(felicidad, mascota.getFelicidad())
        );

        registro.registrar(Accion.DESCANSAR, mascota);

        assertEquals(7, historial.listar(null).get(0).numero());
    }
}
