package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class ServicioPedidos implements Cafeteria {
    private final Repositorio repositorio;
    private final List<Comanda> comandas = new ArrayList<>();
    public ServicioPedidos(Repositorio repositorio) { this.repositorio = Objects.requireNonNull(repositorio); }
    public synchronized Resultado registrar(Solicitud s) {
        Pedido p = Reglas.pedido(Reglas.calcular(s));
        repositorio.guardar(new Registro(p,"ENVIADA"));
        comandas.add(Reglas.comanda(p));
        return new Resultado(p,"ENVIADA",List.of());
    }
    public Resultado consultar(String id) {
        Registro r = repositorio.buscar(id).orElseThrow(() -> new NoSuchElementException("Pedido no encontrado"));
        return new Resultado(r.pedido(),r.entrega(),List.of());
    }
    public synchronized List<Comanda> comandas() { return List.copyOf(comandas); }
}
