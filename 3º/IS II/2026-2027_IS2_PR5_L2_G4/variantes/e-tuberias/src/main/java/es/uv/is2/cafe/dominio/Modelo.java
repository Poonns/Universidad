package es.uv.is2.cafe.dominio;
import java.util.List;
public final class Modelo {
    private Modelo() { }
    public record Linea(String codigo, Integer cantidad) { }
    public record Solicitud(String tipo, List<Linea> lineas, boolean paraLlevar) {
        // Conservamos nulls para que la validación de negocio pueda rechazarlos explícitamente.
        public Solicitud { if (lineas != null) lineas = java.util.Collections.unmodifiableList(new java.util.ArrayList<>(lineas)); }
    }
    public record LineaPrecio(String codigo, int cantidad, int precio) { }
    public record Calculo(List<LineaPrecio> lineas, int subtotal, int descuento, int recargo, int total) {
        public Calculo { lineas = List.copyOf(lineas); }
    }
    public record Pedido(String id, List<LineaPrecio> lineas, int subtotal, int descuento, int recargo, int total, String estado) {
        public Pedido { lineas = List.copyOf(lineas); }
    }
    public record Comanda(String idPedido, List<Linea> lineas) {
        public Comanda { lineas = List.copyOf(lineas); }
    }
    public record Resultado(Pedido pedido, String entrega, List<String> avisos) {
        public Resultado { avisos = List.copyOf(avisos); }
    }
    public record Registro(Pedido pedido, String entrega) { }
}
