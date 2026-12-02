package es.uv.is2.cafe.transporte;
public final class NoDisponible extends RuntimeException {
    public NoDisponible(String mensaje) { super(mensaje); }
    public NoDisponible(String mensaje,Throwable causa) { super(mensaje,causa); }
}
