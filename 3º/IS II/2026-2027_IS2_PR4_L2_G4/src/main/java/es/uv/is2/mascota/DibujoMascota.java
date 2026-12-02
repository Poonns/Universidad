package es.uv.is2.mascota;

import java.awt.*;
import javax.swing.JPanel;

/** Dibujo vectorial proporcionado: no hay que descargar imágenes ni programar animaciones. */
public class DibujoMascota extends JPanel {
    private final Mascota mascota;
    public DibujoMascota(Mascota mascota) {
        this.mascota = mascota; setOpaque(false); setPreferredSize(new Dimension(300, 230));
    }
    @Override protected void paintComponent(Graphics original) {
        super.paintComponent(original);
        Graphics2D g = (Graphics2D) original.create();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        double escala = Math.min(getWidth() / 300.0, getHeight() / 230.0);
        g.translate((getWidth() - 300 * escala) / 2, (getHeight() - 230 * escala) / 2);
        g.scale(escala, escala);
        g.setColor(new Color(225, 233, 228)); g.fillOval(50, 194, 200, 22);
        g.setColor(mascota.getColor().color());
        g.fillOval(81, 102, 138, 108);
        g.fillPolygon(new int[]{75, 82, 129}, new int[]{93, 20, 59}, 3);
        g.fillPolygon(new int[]{171, 218, 225}, new int[]{59, 20, 93}, 3);
        g.fillOval(65, 42, 170, 133);
        g.setColor(new Color(255, 222, 199));
        g.fillPolygon(new int[]{84, 88, 116}, new int[]{75, 35, 60}, 3);
        g.fillPolygon(new int[]{184, 212, 216}, new int[]{60, 35, 75}, 3);
        g.fillOval(108, 146, 84, 55);
        g.setColor(new Color(52, 60, 66));
        g.fillOval(106, 95, 12, 17); g.fillOval(182, 95, 12, 17);
        g.fillOval(145, 116, 10, 7); g.setStroke(new BasicStroke(3, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND));
        if (mascota.getFelicidad() >= 40) g.drawArc(131, 119, 38, 25, 190, 160);
        else g.drawArc(136, 132, 28, 16, 10, 160);
        g.setColor(new Color(225, 132, 128)); g.fillOval(91, 120, 20, 9); g.fillOval(189, 120, 20, 9);
        g.dispose();
    }
}
