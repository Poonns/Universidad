package es.uv.is2.cafe.dominio;
import java.util.*;
/** Contrato de cocina propio; no importa clases ni datos privados de pedidos. */
public record Comanda(String idPedido,List<Linea> lineas) {
    public record Linea(String codigo,Integer cantidad) { }
    public Comanda {
        if (idPedido==null || idPedido.isBlank() || lineas==null || lineas.isEmpty() || lineas.size()>3) throw new IllegalArgumentException("Comanda inválida");
        Set<String> codigos=new HashSet<>();
        for (Linea l:lineas) if (l==null || l.codigo()==null || !Set.of("CAFE","BOCADILLO","FRUTA").contains(l.codigo()) || l.cantidad()==null || l.cantidad()<1 || l.cantidad()>5 || !codigos.add(l.codigo())) throw new IllegalArgumentException("Línea inválida");
        lineas=List.copyOf(lineas);
    }
}
