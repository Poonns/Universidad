package es.uv.is2.mascota;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Test;

class ServicioHistorialTest {
    @Test void listarFiltraEnOrdenYDevuelveListaInmutable() {
        Mascota mascota = new Mascota("Luna");
        RegistroAcciones registro = new RegistroAcciones();
        ServicioHistorial historial = new ServicioHistorial(registro);
        registro.registrar(Accion.JUGAR, mascota);
        registro.registrar(Accion.ALIMENTAR, mascota);
        registro.registrar(Accion.JUGAR, mascota);

        var todos = historial.listar(null);
        assertEquals(
                java.util.List.of(Accion.JUGAR, Accion.ALIMENTAR, Accion.JUGAR),
                todos.stream().map(Evento::accion).toList());
        assertEquals(java.util.List.of(1, 3),
                historial.listar(Accion.JUGAR).stream().map(Evento::numero).toList());
        assertThrows(UnsupportedOperationException.class, todos::clear);
    }

    @Test void resumenCuentaTodoElRegistroYVaciarConservaMascotaYNumeracion() {
        Mascota mascota = new Mascota("Luna");
        RegistroAcciones registro = new RegistroAcciones();
        ServicioHistorial historial = new ServicioHistorial(registro);
        registro.registrar(Accion.ALIMENTAR, mascota);
        registro.registrar(Accion.JUGAR, mascota);
        registro.registrar(Accion.DESCANSAR, mascota);
        registro.registrar(Accion.RENOMBRAR, mascota);
        registro.registrar(Accion.CAMBIAR_COLOR, mascota);

        assertEquals(new ResumenHistorial(5, 1, 1, 1, 2), historial.resumen());
        assertEquals(1, historial.listar(Accion.ALIMENTAR).size());
        assertEquals(new ResumenHistorial(5, 1, 1, 1, 2), historial.resumen());

        historial.vaciar();

        assertTrue(historial.listar(null).isEmpty());
        assertEquals(new ResumenHistorial(0, 0, 0, 0, 0), historial.resumen());
        assertEquals("Luna", mascota.getNombre());
        registro.registrar(Accion.JUGAR, mascota);
        assertEquals(6, historial.listar(null).get(0).numero());
    }
}
