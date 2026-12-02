package es.uv.is2.mascota;

/** Modelo compartido. No contiene temporizadores ni almacenamiento en disco. */
public class Mascota {
    private String nombre;
    private int hambre;
    private int energia;
    private int felicidad;
    private int comidas = 0;

    private ColorMascota color = ColorMascota.MIEL;

    public Mascota(String nombre) { this(nombre, 50, 50, 50); }
    /** Constructor para probar casos límite sin depender de otras funcionalidades. */
    public Mascota(String nombre, int hambre, int energia, int felicidad) {
        if (nombre == null || nombre.isBlank() || nombre.strip().length() > 20)
            throw new IllegalArgumentException("El nombre debe tener entre 1 y 20 caracteres.");
        validarNivel(hambre); validarNivel(energia); validarNivel(felicidad);
        this.nombre = nombre.strip(); this.hambre = hambre;
        this.energia = energia; this.felicidad = felicidad;
    }
    private static void validarNivel(int valor) {
        if (valor < 0 || valor > 100) throw new IllegalArgumentException("Nivel fuera de 0–100.");
    }
    private static int limitar(long valor) { return (int) Math.max(0, Math.min(100, valor)); }
    /** Infraestructura dada: aplica variaciones y satura todos los niveles entre 0 y 100. */
    public void ajustarEstado(int hambre, int energia, int felicidad) {
        this.hambre = limitar((long) this.hambre + hambre);
        this.energia = limitar((long) this.energia + energia);
        this.felicidad = limitar((long) this.felicidad + felicidad);
    }
    public String getNombre() { return nombre; }
    public int getHambre() { return hambre; }
    public int getEnergia() { return energia; }
    public int getFelicidad() { return felicidad; }
    public void incrementarComidas() { this.comidas++; }

    /** F1: añadir contador de comidas y su actualización. Este cero es solo la base inicial. */
    public int getComidas() { return this.comidas; }
    /** F4: añadir campo color, inicialmente MIEL; devolver aquí su valor real. */
    public ColorMascota getColor() { return color; }
    /** F4: valida con las mismas reglas del constructor antes de cambiar el nombre. */
    public void cambiarNombre(String nombre) {
        if (nombre == null || nombre.isBlank() || nombre.strip().length() > 20)
            throw new IllegalArgumentException("El nombre debe tener entre 1 y 20 caracteres.");
        this.nombre = nombre.strip();
    }
    /** F4: rechaza null antes de modificar el color. */
    public void cambiarColor(ColorMascota color) {
        if (color == null) throw new IllegalArgumentException("El color no puede ser nulo.");
        this.color = color;
    }
    /** F1 y F2 deben editar ESTA MISMA línea desde la base inicial.
     * F1 añade hambre <= 80. F2 añade energia >= 20. La integración conservará ambas. */
    public boolean puedeJugar() {
        return this.energia >= 20 && this.hambre <= 80;
    }
}
