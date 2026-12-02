package es.uv.is2.cafe.dominio;
import java.util.*;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class Reglas {
    private Reglas() { }
    public static final Map<String,Integer> CATALOGO = Map.of("CAFE",150,"BOCADILLO",350,"FRUTA",100);
    public static void validar(Solicitud s) {
        if (s == null || !("NORMAL".equals(s.tipo()) || "ESTUDIANTE".equals(s.tipo())))
            throw new IllegalArgumentException("Tipo de cliente inválido");
        if (s.lineas() == null || s.lineas().isEmpty() || s.lineas().size() > 3)
            throw new IllegalArgumentException("Se requieren entre 1 y 3 líneas");
        Set<String> vistos = new HashSet<>();
        for (Linea l : s.lineas()) {
            if (l == null || l.codigo() == null || !CATALOGO.containsKey(l.codigo()) ||
                l.cantidad() == null || l.cantidad() < 1 || l.cantidad() > 5 || !vistos.add(l.codigo()))
                throw new IllegalArgumentException("Producto, cantidad o repetición inválidos");
        }
    }
    public static Calculo calcular(Solicitud s) {
        // TODO A1: extraer de base/Monolito la validación y el cálculo, sin dependencias externas.
        throw new UnsupportedOperationException("PENDIENTE A1");
    }
    public static Pedido pedido(Calculo c) {
        return new Pedido(UUID.randomUUID().toString(),c.lineas(),c.subtotal(),c.descuento(),c.recargo(),c.total(),"CONFIRMADO");
    }
    public static Comanda comanda(Pedido p) {
        return new Comanda(p.id(),p.lineas().stream().map(l -> new Linea(l.codigo(),l.cantidad())).toList());
    }
}
