public class ReglaDescanso {
// Precondicion: energia es un entero entre 0 y 100.
    public static int energiaTrasDescanso(int energia) {
        if (energia == 100) {
            throw new IllegalArgumentException("No necesita descansar");
        }
        int resultado = energia + 30;
        if (resultado > 100) {
            return 100;
        }
        return resultado;
    }
    
}

 