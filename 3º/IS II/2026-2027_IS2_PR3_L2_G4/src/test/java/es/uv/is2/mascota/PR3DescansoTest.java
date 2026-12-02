package es.uv.is2.mascota;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class PR3DescansoTest {

    // R1: con energía 100 el descanso se rechaza y la mascota queda como estaba.
    @Test
    void descansarConEnergiaMaximaRechazaSinCambios() {
        Mascota m = new Mascota("Luna", 50, 100, 50);
        String nombreInicial = m.getNombre();
        ColorMascota colorInicial = m.getColor();
        int comidasIniciales = m.getComidas();
        ServicioDescanso servicio = new ServicioDescanso(m);

        assertThrows(IllegalArgumentException.class, () -> servicio.descansar());

        assertAll("El rechazo no debe modificar la mascota",
                () -> assertEquals(50, m.getHambre(), "hambre"),
                () -> assertEquals(100, m.getEnergia(), "energia"),
                () -> assertEquals(50, m.getFelicidad(), "felicidad"),
                () -> assertEquals(nombreInicial, m.getNombre(), "nombre"),
                () -> assertEquals(colorInicial, m.getColor(), "color"),
                () -> assertEquals(comidasIniciales, m.getComidas(), "comidas"));
    }
}
