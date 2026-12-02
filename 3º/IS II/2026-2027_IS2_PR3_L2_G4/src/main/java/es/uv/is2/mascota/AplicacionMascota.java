package es.uv.is2.mascota;

import java.awt.GraphicsEnvironment;
import javax.swing.*;

public class AplicacionMascota {
    public static void main(String[] args) {
        if (args.length > 0) {
            ConsolaMascota.main(args);
            return;
        }
        if (GraphicsEnvironment.isHeadless()) {
            System.err.println("La ventana necesita un escritorio gráfico. Las pruebas funcionan sin pantalla con ./mvnw verify.");
            return;
        }
        SwingUtilities.invokeLater(() -> {
            JFrame ventana = new JFrame("Mi mascota · PR3");
            ventana.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
            ventana.setContentPane(new PanelMascota(new Mascota("Luna"), new RegistroAcciones()));
            ventana.pack(); ventana.setMinimumSize(ventana.getSize()); ventana.setLocationRelativeTo(null); ventana.setVisible(true);
        });
    }
}
