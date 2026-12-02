package es.uv.is2.cafe;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cafeteria;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class Monolito implements Cafeteria {
    private final Map<String,Pedido> pedidos = new LinkedHashMap<>();
    private final List<Comanda> comandas = new ArrayList<>();
    public synchronized Resultado registrar(Solicitud s) {
        Map<String,Integer> catalogo = Map.of("CAFE",150,"BOCADILLO",350,"FRUTA",100);
        if (s == null || !("NORMAL".equals(s.tipo()) || "ESTUDIANTE".equals(s.tipo())) ||
            s.lineas() == null || s.lineas().isEmpty() || s.lineas().size() > 3)
            throw new IllegalArgumentException("Solicitud inválida");
        Set<String> vistos = new HashSet<>();
        List<LineaPrecio> precios = new ArrayList<>();
        int subtotal = 0;
        for (Linea l : s.lineas()) {
            if (l == null || l.codigo() == null || !catalogo.containsKey(l.codigo()) || l.cantidad() == null ||
                l.cantidad() < 1 || l.cantidad() > 5 || !vistos.add(l.codigo())) throw new IllegalArgumentException("Línea inválida");
            int precio = catalogo.get(l.codigo());
            precios.add(new LineaPrecio(l.codigo(),l.cantidad(),precio));
            subtotal += precio*l.cantidad();
        }
        int descuento = "ESTUDIANTE".equals(s.tipo()) && subtotal >= 1000 ? 100 : 0;
        Pedido p = new Pedido(UUID.randomUUID().toString(),precios,subtotal,descuento,0,subtotal-descuento,"CONFIRMADO");
        pedidos.put(p.id(),p);
        comandas.add(new Comanda(p.id(),s.lineas()));
        return new Resultado(p,"ENVIADA",List.of());
    }
    public synchronized Resultado consultar(String id) {
        Pedido p = pedidos.get(id);
        if (p == null) throw new NoSuchElementException("Pedido no encontrado");
        return new Resultado(p,"ENVIADA",List.of());
    }
    public synchronized List<Comanda> comandas() { return List.copyOf(comandas); }
}
