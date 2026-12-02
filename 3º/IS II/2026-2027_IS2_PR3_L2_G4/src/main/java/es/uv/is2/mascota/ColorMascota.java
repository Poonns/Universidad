package es.uv.is2.mascota;

import java.awt.Color;

public enum ColorMascota {
    MIEL("Miel", new Color(239, 181, 94)),
    CORAL("Coral", new Color(237, 139, 130)),
    LAVANDA("Lavanda", new Color(166, 153, 212));
    private final String etiqueta;
    private final Color color;
    ColorMascota(String etiqueta, Color color) { this.etiqueta = etiqueta; this.color = color; }
    public Color color() { return color; }
    @Override public String toString() { return etiqueta; }
}
