package es.uv.is2.mascota;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class InicialTest {
    @Test void estadoInicial() {
        Mascota m = new Mascota("Luna");
        assertEquals(50, m.getHambre());
        assertEquals(50, m.getEnergia());
        assertEquals(50, m.getFelicidad());
        assertEquals("Luna", m.getNombre());
    }

    @Test void juegoHabitual() {
        Mascota m = new Mascota("Luna");
        new ServicioJuego(m).jugar();
        assertEquals(60, m.getHambre());
        assertEquals(30, m.getEnergia());
        assertEquals(65, m.getFelicidad());
    }

    @Test void rechazoConHambreYEnergiaInadecuadas() {
        Mascota m = new Mascota("Luna", 90, 10, 50);
        assertThrows(IllegalArgumentException.class, () -> new ServicioJuego(m).jugar());
        assertEquals(90, m.getHambre());
        assertEquals(10, m.getEnergia());
    }

    @Test void nombreHabitual() {
        Mascota m = new Mascota("Luna");
        new ServicioAspecto(m).renombrar("Nube");
        assertEquals("Nube", m.getNombre());
    }
}
