public class ReglaJuego {
    public static boolean puedeJugar(int hambre, int energia) {
        boolean hambrePermitida = hambre <= 80;
        boolean energiaSuficiente = energia >= 20;
        if (hambrePermitida || energiaSuficiente) {
            return true;
        }
        return false;
    }

    public static void main(String[] args) {
        if (args.length != 2) {
            throw new IllegalArgumentException("Uso: java ReglaJuego.java HAMBRE ENERGIA");
        }
        System.out.println(puedeJugar(Integer.parseInt(args[0]), Integer.parseInt(args[1])));
    }
}
