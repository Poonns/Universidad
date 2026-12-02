package es.uv.is2.mascota;

public class FuncionalidadPendienteException extends UnsupportedOperationException {
    public FuncionalidadPendienteException(String funcion) {
        super("PENDIENTE DE IMPLEMENTAR: " + funcion);
    }
}
