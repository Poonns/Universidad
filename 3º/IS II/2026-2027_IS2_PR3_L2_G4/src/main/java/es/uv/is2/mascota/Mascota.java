package es.uv.is2.mascota;

public class Mascota {
    private String nombre;
    private int hambre;
    private int energia;
    private int felicidad;
    private int comidas = 0;
    private ColorMascota color = ColorMascota.MIEL;

    public Mascota(String nombre) {
        this(nombre, 50, 50, 50);
    }

    public Mascota(String nombre, int hambre, int energia, int felicidad) {
        if (nombre == null || nombre.isBlank() || nombre.strip().length() > 20) {
            throw new IllegalArgumentException(
                "El nombre debe tener entre 1 y 20 caracteres."
            );
        }
        validarNivel(hambre);
        validarNivel(energia);
        validarNivel(felicidad);
        this.nombre = nombre.strip();
        this.hambre = hambre;
        this.energia = energia;
        this.felicidad = felicidad;
    }

    private static void validarNivel(int valor) {
        if (valor < 0 || valor > 100) {
            throw new IllegalArgumentException("Nivel fuera de 0–100.");
        }
    }

    private static int limitar(long valor) {
        return (int) Math.max(0, Math.min(100, valor));
    }

    public void ajustarEstado(int hambre, int energia, int felicidad) {
        this.hambre = limitar((long) this.hambre + hambre);
        this.energia = limitar((long) this.energia + energia);
        this.felicidad = (int) Math.max(0, (long) this.felicidad + felicidad);
    }

    public String getNombre() { return nombre; }
    public int getHambre() { return hambre; }
    public int getEnergia() { return energia; }
    public int getFelicidad() { return felicidad; }
    public int getComidas() { return comidas; }
    public ColorMascota getColor() { return color; }

    public void registrarComida() {
        comidas++;
    }

    public boolean puedeJugar() {
        return hambre <= 80 && energia > 20;
    }

    public void cambiarNombre(String nombre) {
        if (nombre == null || nombre.isBlank() || nombre.length() > 20) {
            throw new IllegalArgumentException(
                "El nombre debe tener entre 1 y 20 caracteres."
            );
        }
        this.nombre = nombre.strip();
    }

    public void cambiarColor(ColorMascota color) {
        if (color == null) {
            throw new IllegalArgumentException("Debes elegir un color.");
        }
        this.color = color;
    }
}
