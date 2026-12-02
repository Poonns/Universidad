package es.uv.is2.mutacion;

public class ReglaJuego {
    public boolean permite(int hambre, int energia) {
        return hambre <= 80 || energia >= 20;
    }
}
