package es.uv.is2.mascota;

/** Ejecuta un caso sobre un servicio, sin ventana ni registro de eventos. */
public final class ConsolaMascota {
    private ConsolaMascota() { }

    public static void main(String[] args) {
        if (args.length < 5 || !"--caso".equals(args[0])) {
            throw new IllegalArgumentException(
                "Uso: --caso jugar|descansar|renombrar HAMBRE ENERGIA FELICIDAD [NOMBRE]");
        }
        Mascota mascota = new Mascota("Luna", Integer.parseInt(args[2]),
                Integer.parseInt(args[3]), Integer.parseInt(args[4]));
        Runnable operacion = switch (args[1]) {
            case "jugar" -> new ServicioJuego(mascota)::jugar;
            case "descansar" -> new ServicioDescanso(mascota)::descansar;
            case "renombrar" -> {
                if (args.length != 6) {
                    throw new IllegalArgumentException("Renombrar requiere un nombre entre comillas.");
                }
                yield () -> new ServicioAspecto(mascota).renombrar(args[5]);
            }
            default -> throw new IllegalArgumentException("Operacion desconocida: " + args[1]);
        };
        ejecutar(mascota, operacion);
    }

    private static void ejecutar(Mascota mascota, Runnable operacion) {
        System.out.println("ANTES " + estado(mascota));
        try {
            operacion.run();
            System.out.println("RESULTADO aceptada");
        } catch (IllegalArgumentException ex) {
            System.out.println("RESULTADO rechazada: " + ex.getClass().getSimpleName() + ": " + ex.getMessage());
        }
        System.out.println("DESPUES " + estado(mascota));
    }

    private static String estado(Mascota m) {
        return "nombre=" + m.getNombre() + " hambre=" + m.getHambre()
                + " energia=" + m.getEnergia() + " felicidad=" + m.getFelicidad()
                + " comidas=" + m.getComidas() + " color=" + m.getColor();
    }
}
