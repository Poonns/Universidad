
public class PruebasDescanso {

    public static void main(String[] args) {
        comprobar("D1", 50, 80, false);
        comprobar("D2", 80, 100, false);
        comprobar("D3", 70, 100, false);
        comprobar("D4", 100, 0, true);
    }

    public static void comprobar(String id, int entrada,
                                 int esperado, boolean esperaExcepcion) {
        String expectativa;
        String observacion;
        boolean correcto;

        if (esperaExcepcion) {
            expectativa = "Excepcion IllegalArgumentException";

            try {
                int resultado = ReglaDescanso.energiaTrasDescanso(entrada);
                observacion = "Retorno " + resultado;
                correcto = false;
            } catch (IllegalArgumentException e) {
                observacion = "Excepcion IllegalArgumentException";
                correcto = true;
            } catch (Exception e) {
                observacion = "Excepcion inesperada: "
                        + e.getClass().getSimpleName();
                correcto = false;
            }
        } else {
            expectativa = "Retorno " + esperado;

            try {
                int resultado = ReglaDescanso.energiaTrasDescanso(entrada);
                observacion = "Retorno " + resultado;
                correcto = resultado == esperado;
            } catch (Exception e) {
                observacion = "Excepcion inesperada: "
                        + e.getClass().getSimpleName();
                correcto = false;
            }
        }

        System.out.println(
                id + " | Entrada: " + entrada
                + " | Expectativa: " + expectativa
                + " | Observacion: " + observacion
                + " | " + (correcto ? "C" : "F")
        );
    }
}
