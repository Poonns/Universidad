package es.uv.is2.mascota;

import java.awt.Component;
import java.awt.Container;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;
import javax.swing.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.MethodSource;
import static org.junit.jupiter.api.Assertions.*;

class ComportamientoMascotaTest {
    @ParameterizedTest
    @CsvSource({
        "50,50,true,60,30,65", "81,50,false,81,50,50",
        "50,19,false,50,19,50", "81,19,false,81,19,50",
        "79,50,true,89,30,65", "80,50,true,90,30,65",
        "50,20,true,60,0,65", "50,21,true,60,1,65",
        "80,20,true,90,0,65"
    })
    void juegoSegunDecisionYLimites(int h, int e, boolean permitido,
                                   int finalH, int finalE, int finalF) {
        Mascota m = new Mascota("Luna", h, e, 50);
        assertEquals(permitido, m.puedeJugar());
        if (permitido) new ServicioJuego(m).jugar();
        else assertThrows(IllegalArgumentException.class, () -> new ServicioJuego(m).jugar());
        niveles(m, finalH, finalE, finalF);
        assertEquals("Luna", m.getNombre());
        assertEquals(ColorMascota.MIEL, m.getColor());
        assertEquals(0, m.getComidas());
    }

    @Test void juegoSaturaFelicidad() {
        Mascota m = new Mascota("Luna", 50, 50, 95);
        new ServicioJuego(m).jugar();
        niveles(m, 60, 30, 100);
    }

    static Stream<Arguments> nombres() {
        return Stream.of(
            Arguments.of(null, false, "Luna"),
            Arguments.of("", false, "Luna"),
            Arguments.of("   ", false, "Luna"),
            Arguments.of("a", true, "a"),
            Arguments.of("a".repeat(20), true, "a".repeat(20)),
            Arguments.of("a".repeat(21), false, "Luna"),
            Arguments.of(" Nube ", true, "Nube"),
            Arguments.of(" " + "a".repeat(20) + " ", true, "a".repeat(20))
        );
    }

    @ParameterizedTest
    @MethodSource("nombres")
    void nombreSegunParticiones(String entrada, boolean valido, String esperado) {
        Mascota m = new Mascota("Luna");
        var servicio = new ServicioAspecto(m);
        if (valido) servicio.renombrar(entrada);
        else assertThrows(IllegalArgumentException.class, () -> servicio.renombrar(entrada));
        assertEquals(esperado, m.getNombre());
        niveles(m, 50, 50, 50);
        assertEquals(ColorMascota.MIEL, m.getColor());
        assertEquals(0, m.getComidas());
    }

    @Test void secuenciaDeEstados() {
        Mascota m = new Mascota("Luna", 50, 40, 50);
        ServicioJuego juego = new ServicioJuego(m);
        assertTrue(m.puedeJugar());
        juego.jugar(); niveles(m, 60, 20, 65);
        assertTrue(m.puedeJugar());
        juego.jugar(); niveles(m, 70, 0, 80);
        assertFalse(m.puedeJugar());
        assertThrows(IllegalArgumentException.class, juego::jugar);
        niveles(m, 70, 0, 80);
        new ServicioDescanso(m).descansar(); niveles(m, 75, 30, 80);
        assertTrue(m.puedeJugar());
    }

    @Test void aceptacionEnInterfaz() throws Exception {
        List<String> observaciones = new ArrayList<>();
        SwingUtilities.invokeAndWait(() -> {
            Mascota m = new Mascota("Luna");
            RegistroAcciones r = new RegistroAcciones();
            PanelMascota panel = new PanelMascota(m, r);
            observaciones.add(foto(m, r));
            ((JButton) buscar(panel, "Jugar")).doClick();
            ((JButton) buscar(panel, "Jugar")).doClick();
            observaciones.add(foto(m, r));
            ((JButton) buscar(panel, "Jugar")).doClick();
            observaciones.add(foto(m, r));
            observaciones.add(((JLabel) buscar(panel, "estado")).getText());
            ((JButton) buscar(panel, "Descansar")).doClick();
            observaciones.add(foto(m, r));
            ((JTextField) buscar(panel, "nombre")).setText("Nube");
            ((JButton) buscar(panel, "Renombrar")).doClick();
            observaciones.add(foto(m, r));
            observaciones.add(((JLabel) buscar(panel, "nombreVisible")).getText());
            observaciones.add(r.eventos().get(3).accion().name());
        });
        assertEquals("Luna:50/50/50:0", observaciones.get(0));
        assertEquals("Luna:70/10/80:2", observaciones.get(1));
        assertEquals("Luna:70/10/80:2", observaciones.get(2));
        assertTrue(observaciones.get(3).startsWith("No se puede:"));
        assertEquals("Luna:75/40/80:3", observaciones.get(4));
        assertEquals("Nube:75/40/80:4", observaciones.get(5));
        assertEquals("Nube", observaciones.get(6));
        assertEquals("RENOMBRAR", observaciones.get(7));
    }

    private static void niveles(Mascota m, int h, int e, int f) {
        assertAll(() -> assertEquals(h, m.getHambre()),
                  () -> assertEquals(e, m.getEnergia()),
                  () -> assertEquals(f, m.getFelicidad()));
    }
    private static String foto(Mascota m, RegistroAcciones r) {
        return m.getNombre() + ":" + m.getHambre() + "/" + m.getEnergia()
            + "/" + m.getFelicidad() + ":" + r.eventos().size();
    }
    private static Component buscar(Container padre, String nombre) {
        for (Component c : padre.getComponents()) {
            if (nombre.equals(c.getName())) return c;
            if (c instanceof Container hijo) {
                Component encontrado = buscar(hijo, nombre);
                if (encontrado != null) return encontrado;
            }
        }
        return null;
    }
}
