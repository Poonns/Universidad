package es.uv.is2.mascota;

import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.File;
import javax.imageio.ImageIO;
import javax.swing.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class PanelMascotaTest {
    private static Component buscar(Container padre, String nombre) {
        for (Component c : padre.getComponents()) {
            if (nombre.equals(c.getName())) return c;
            if (c instanceof Container contenedor) {
                Component resultado = buscar(contenedor, nombre); if (resultado != null) return resultado;
            }
        }
        return null;
    }
    private static void distribuir(Container c) {
        c.doLayout(); for (Component hijo : c.getComponents()) if (hijo instanceof Container contenedor) distribuir(contenedor);
    }
    @Test void barrasRepresentanElModeloYSeActualizan() throws Exception {
        SwingUtilities.invokeAndWait(() -> {
            Mascota m = new Mascota("Luna", 10, 20, 30);
            PanelMascota p = new PanelMascota(m, new RegistroAcciones());
            assertEquals(10, ((JProgressBar) buscar(p, "hambre")).getValue());
            assertEquals(20, ((JProgressBar) buscar(p, "energia")).getValue());
            m.ajustarEstado(0, 30, 20); p.refrescar();
            assertEquals(50, ((JProgressBar) buscar(p, "energia")).getValue());
            assertEquals(50, ((JProgressBar) buscar(p, "felicidad")).getValue());
        });
    }
    @Test void nombreVacioNoSeAplicaNiSeRegistra() throws Exception {
        SwingUtilities.invokeAndWait(() -> {
            Mascota m = new Mascota("Luna"); RegistroAcciones r = new RegistroAcciones();
            PanelMascota p = new PanelMascota(m, r);
            ((JTextField) buscar(p, "nombre")).setText(" ");
            ((JButton) buscar(p, "Renombrar")).doClick();
            assertEquals("Luna", m.getNombre()); assertTrue(r.eventos().isEmpty());
            assertFalse(((JLabel) buscar(p, "estado")).getText().startsWith("Acción realizada"));
        });
    }
    @Test void filtroNoCambiaLaMascotaNiCreaEventos() throws Exception {
        SwingUtilities.invokeAndWait(() -> {
            Mascota m = new Mascota("Luna"); RegistroAcciones r = new RegistroAcciones();
            PanelMascota p = new PanelMascota(m, r);
            ((JComboBox<?>) buscar(p, "filtro")).setSelectedIndex(2);
            assertEquals(50, m.getHambre()); assertTrue(r.eventos().isEmpty());
        });
    }
    @Test void panelSePuedeDibujarSinPantalla() throws Exception {
        SwingUtilities.invokeAndWait(() -> {
            PanelMascota p = new PanelMascota(new Mascota("Luna"), new RegistroAcciones());
            p.setSize(p.getPreferredSize()); distribuir(p);
            BufferedImage imagen = new BufferedImage(p.getWidth(), p.getHeight(), BufferedImage.TYPE_INT_RGB);
            Graphics2D g = imagen.createGraphics(); p.printAll(g); g.dispose();
            assertNotEquals(imagen.getRGB(0, 0), imagen.getRGB(250, 250));
            String salida = System.getProperty("capturaMascota");
            if (salida != null) {
                try { ImageIO.write(imagen, "png", new File(salida)); }
                catch (java.io.IOException e) { throw new AssertionError(e); }
            }
        });
    }
}
