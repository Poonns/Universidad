package es.uv.is2.mascota;

import java.awt.*;
import javax.swing.*;
import javax.swing.border.EmptyBorder;

/** Ventana ya conectada a los cinco servicios; la tarea del alumnado está en el modelo y los servicios. */
public class PanelMascota extends JPanel {
    private final Mascota mascota;
    private final ServicioHistorial historial;
    private final JLabel nombre = new JLabel("", SwingConstants.CENTER);
    private final JLabel comidas = new JLabel("", SwingConstants.CENTER);
    private final JLabel estado = new JLabel("Elige una acción para cuidar a tu mascota.");
    private final JLabel resumen = new JLabel(" ");
    private final JProgressBar hambre = barra("hambre", new Color(218, 140, 79));
    private final JProgressBar energia = barra("energia", new Color(77, 151, 148));
    private final JProgressBar felicidad = barra("felicidad", new Color(158, 131, 192));
    private final DefaultListModel<String> eventos = new DefaultListModel<>();
    private final JComboBox<String> filtro = new JComboBox<>(new String[]{"Todas", "Alimentar", "Jugar", "Descansar", "Renombrar", "Cambiar color"});
    private final DibujoMascota dibujo;

    public PanelMascota(Mascota mascota, RegistroAcciones registro) {
        this.mascota = mascota; this.historial = new ServicioHistorial(registro);
        var control = new ControladorMascota(mascota, registro);
        var alimentacion = new ServicioAlimentacion(mascota);
        var juego = new ServicioJuego(mascota);
        var descanso = new ServicioDescanso(mascota);
        var aspecto = new ServicioAspecto(mascota);
        dibujo = new DibujoMascota(mascota);
        setLayout(new BorderLayout(18, 16)); setBorder(new EmptyBorder(22, 24, 20, 24));
        setBackground(new Color(246, 248, 245)); setPreferredSize(new Dimension(1000, 680));
        JLabel titulo = new JLabel("Mi mascota"); titulo.setFont(new Font(Font.SANS_SERIF, Font.BOLD, 30));
        JLabel subtitulo = new JLabel("Cuida a tu compañera · cada botón, una acción · sin prisas ni temporizadores");
        JPanel cabecera = bloque(new GridLayout(2, 1, 0, 5)); cabecera.add(titulo); cabecera.add(subtitulo); add(cabecera, BorderLayout.NORTH);
        JPanel cuerpo = bloque(new GridLayout(1, 2, 24, 0)); add(cuerpo, BorderLayout.CENTER);
        JPanel ficha = bloque(new BorderLayout(0, 8)); cuerpo.add(ficha);
        nombre.setFont(new Font(Font.SANS_SERIF, Font.BOLD, 23)); ficha.add(nombre, BorderLayout.NORTH);
        JPanel retrato = bloque(new BorderLayout()); retrato.add(dibujo, BorderLayout.CENTER); retrato.add(comidas, BorderLayout.SOUTH); ficha.add(retrato, BorderLayout.CENTER);
        JPanel niveles = bloque(new GridLayout(6, 1, 0, 4));
        niveles.add(new JLabel("Hambre · menos es mejor")); niveles.add(hambre);
        niveles.add(new JLabel("Energía")); niveles.add(energia);
        niveles.add(new JLabel("Felicidad")); niveles.add(felicidad); ficha.add(niveles, BorderLayout.SOUTH);
        JPanel diario = bloque(new BorderLayout(0, 10)); cuerpo.add(diario);
        JPanel encabezado = bloque(new BorderLayout(8, 0)); encabezado.add(new JLabel("Historial de la sesión"), BorderLayout.WEST);
        filtro.setName("filtro"); encabezado.add(filtro, BorderLayout.EAST); diario.add(encabezado, BorderLayout.NORTH);
        JList<String> lista = new JList<>(eventos); lista.setName("historial"); lista.setFixedCellHeight(28);
        diario.add(new JScrollPane(lista), BorderLayout.CENTER);
        JPanel pieHistorial = bloque(new GridLayout(2, 1, 0, 5)); pieHistorial.add(resumen);
        pieHistorial.add(boton("Vaciar historial", () -> ejecutarVista(() -> historial.vaciar(), "Historial vaciado.")));
        diario.add(pieHistorial, BorderLayout.SOUTH);
        JPanel pie = bloque(new GridLayout(3, 1, 0, 9)); add(pie, BorderLayout.SOUTH);
        JPanel acciones = bloque(new GridLayout(1, 3, 10, 0)); pie.add(acciones);
        acciones.add(boton("Alimentar", () -> accion(control, Accion.ALIMENTAR, alimentacion::alimentar)));
        acciones.add(boton("Jugar", () -> accion(control, Accion.JUGAR, juego::jugar)));
        acciones.add(boton("Descansar", () -> accion(control, Accion.DESCANSAR, descanso::descansar)));
        JPanel personalizar = bloque(new FlowLayout(FlowLayout.LEFT, 8, 0)); pie.add(personalizar);
        JTextField entrada = new JTextField(mascota.getNombre(), 10); entrada.setName("nombre");
        personalizar.add(new JLabel("Nombre:")); personalizar.add(entrada);
        personalizar.add(boton("Renombrar", () -> accion(control, Accion.RENOMBRAR, () -> aspecto.renombrar(entrada.getText()))));
        JComboBox<ColorMascota> colores = new JComboBox<>(ColorMascota.values()); colores.setName("color"); colores.setSelectedItem(mascota.getColor());
        personalizar.add(colores);
        personalizar.add(boton("Cambiar color", () -> accion(control, Accion.CAMBIAR_COLOR, () -> aspecto.cambiarColor((ColorMascota) colores.getSelectedItem()))));
        estado.setName("estado"); pie.add(estado); filtro.addActionListener(e -> refrescarHistorial()); refrescar();
    }
    private static JPanel bloque(LayoutManager layout) { JPanel p = new JPanel(layout); p.setOpaque(false); return p; }
    private static JProgressBar barra(String nombre, Color color) {
        var b = new JProgressBar(0, 100); b.setName(nombre); b.setStringPainted(true); b.setForeground(color); return b;
    }
    private static JButton boton(String texto, Runnable operacion) {
        JButton b = new JButton(texto); b.setName(texto); b.addActionListener(e -> operacion.run()); return b;
    }
    private void accion(ControladorMascota control, Accion accion, Runnable operacion) {
        ejecutarVista(() -> control.ejecutar(accion, operacion), "Acción realizada: " + accion);
    }
    private void ejecutarVista(Runnable operacion, String mensaje) {
        try { operacion.run(); estado.setText(mensaje); }
        catch (FuncionalidadPendienteException e) { estado.setText(e.getMessage()); }
        catch (IllegalArgumentException e) { estado.setText("No se puede: " + e.getMessage()); }
        refrescar();
    }
    public void refrescar() {
        nombre.setText(mascota.getNombre()); comidas.setText("Comidas recibidas: " + mascota.getComidas());
        hambre.setValue(mascota.getHambre()); energia.setValue(mascota.getEnergia()); felicidad.setValue(mascota.getFelicidad());
        dibujo.repaint(); refrescarHistorial();
    }
    private void refrescarHistorial() {
        eventos.clear();
        try {
            Accion seleccion = filtro.getSelectedIndex() == 0 ? null : Accion.values()[filtro.getSelectedIndex() - 1];
            for (Evento e : historial.listar(seleccion)) eventos.addElement(e.toString());
            ResumenHistorial r = historial.resumen();
            resumen.setText("<html>Total: " + r.total() + " · Comidas: " + r.comidas()
                + " · Juegos: " + r.juegos() + "<br>Descansos: " + r.descansos()
                + " · Cambios de aspecto: " + r.cambiosAspecto() + "</html>");
        } catch (FuncionalidadPendienteException e) {
            eventos.addElement("F5 pendiente: aquí aparecerán las acciones."); resumen.setText("Resumen pendiente");
        }
    }
}
