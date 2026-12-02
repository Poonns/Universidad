package es.uv.is2.mascota;

import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.File;
import java.util.concurrent.atomic.AtomicReference;
import javax.imageio.ImageIO;
import javax.swing.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class RegresionMascotaTest {
    @Test void energiaVeintePermiteJugar() {
        Mascota m = new Mascota("Luna", 80, 20, 50);
        assertTrue(m.puedeJugar(), "El limite 20 esta incluido");
        new ServicioJuego(m).jugar();
        assertEquals(0, m.getEnergia());
    }

    @Test void nombreSeValidaDespuesDeRecortar() {
        Mascota m = new Mascota("Luna");
        assertDoesNotThrow(() -> new ServicioAspecto(m).renombrar(" " + "a".repeat(20) + " "));
        assertEquals("a".repeat(20), m.getNombre());
    }

    @Test void felicidadSeSaturaEnCien() {
        Mascota m = new Mascota("Luna", 50, 50, 95);
        new ServicioJuego(m).jugar();
        assertEquals(100, m.getFelicidad());
    }

    @Test void eventoContieneEstadoPosterior() {
        Mascota m = new Mascota("Luna", 50, 50, 50);
        String nombre = m.getNombre();
        ColorMascota color = m.getColor();
        int comidas = m.getComidas();
        RegistroAcciones r = new RegistroAcciones();
        ControladorMascota control = new ControladorMascota(m, r);
        ServicioJuego juego = new ServicioJuego(m);
        assertTrue(r.eventos().isEmpty());

        control.ejecutar(Accion.JUGAR, () -> juego.jugar());

        assertEquals(1, r.eventos().size());
        Evento e = r.eventos().get(0);
        assertAll(
            () -> assertEquals(60, m.getHambre(), "Hambre de la mascota"),
            () -> assertEquals(30, m.getEnergia(), "Energia de la mascota"),
            () -> assertEquals(65, m.getFelicidad(), "Felicidad de la mascota"),
            () -> assertEquals(nombre, m.getNombre()),
            () -> assertEquals(color, m.getColor()),
            () -> assertEquals(comidas, m.getComidas()),
            () -> assertEquals(Accion.JUGAR, e.accion()),
            () -> assertEquals(60, e.hambre(), "Hambre del evento"),
            () -> assertEquals(30, e.energia(), "Energia del evento"),
            () -> assertEquals(65, e.felicidad(), "Felicidad del evento"));
    }

    @Test void rechazoNoGeneraEvento() {
        Mascota m = new Mascota("Luna", 50, 19, 50);
        String nombre = m.getNombre();
        ColorMascota color = m.getColor();
        int comidas = m.getComidas();
        RegistroAcciones r = new RegistroAcciones();
        ControladorMascota control = new ControladorMascota(m, r);
        ServicioJuego juego = new ServicioJuego(m);
        assertTrue(r.eventos().isEmpty());

        assertThrows(IllegalArgumentException.class,
                     () -> control.ejecutar(Accion.JUGAR, () -> juego.jugar()));

        assertAll(
            () -> assertEquals(50, m.getHambre()),
            () -> assertEquals(19, m.getEnergia()),
            () -> assertEquals(50, m.getFelicidad()),
            () -> assertEquals(nombre, m.getNombre()),
            () -> assertEquals(color, m.getColor()),
            () -> assertEquals(comidas, m.getComidas()),
            () -> assertTrue(r.eventos().isEmpty(), "Un rechazo no debe dejar eventos"));
    }

    @Test void descansoRechazadoConservaEstado() {
        Mascota m = new Mascota("Luna", 50, 100, 50);
        String nombre = m.getNombre();
        ColorMascota color = m.getColor();
        int comidas = m.getComidas();
        ServicioDescanso servicio = new ServicioDescanso(m);
        assertThrows(IllegalArgumentException.class, () -> servicio.descansar());
        assertAll(
            () -> assertEquals(50, m.getHambre(), "Un rechazo conserva el hambre"),
            () -> assertEquals(100, m.getEnergia()),
            () -> assertEquals(50, m.getFelicidad()),
            () -> assertEquals(nombre, m.getNombre()),
            () -> assertEquals(color, m.getColor()),
            () -> assertEquals(comidas, m.getComidas()));
    }

    @Test void nombreVisibleTrasRenombrar() throws Exception {
        AtomicReference<String> visible = new AtomicReference<>();
        AtomicReference<String> modelo = new AtomicReference<>();
        SwingUtilities.invokeAndWait(() -> {
            Mascota m = new Mascota("Luna");
            PanelMascota panel = new PanelMascota(m, new RegistroAcciones());
            ((JTextField) buscar(panel, "nombre")).setText("Nube");
            ((JButton) buscar(panel, "Renombrar")).doClick();
            modelo.set(m.getNombre());
            visible.set(((JLabel) buscar(panel, "nombreVisible")).getText());
            String captura = System.getProperty("capturaMascota");
            if (captura != null) {
                panel.setSize(panel.getPreferredSize());
                distribuir(panel);
                BufferedImage imagen = new BufferedImage(panel.getWidth(), panel.getHeight(), BufferedImage.TYPE_INT_RGB);
                Graphics2D g = imagen.createGraphics();
                panel.printAll(g); g.dispose();
                try { ImageIO.write(imagen, "png", new File(captura)); }
                catch (java.io.IOException ex) { throw new RuntimeException(ex); }
            }
        });
        assertEquals("Nube", modelo.get());
        assertEquals("Nube", visible.get());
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
    private static void distribuir(Container c) {
        c.doLayout();
        for (Component hijo : c.getComponents()) if (hijo instanceof Container sub) distribuir(sub);
    }
}
