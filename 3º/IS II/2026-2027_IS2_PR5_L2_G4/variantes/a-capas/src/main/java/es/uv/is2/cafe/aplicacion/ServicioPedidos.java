package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class ServicioPedidos implements Cafeteria {
    private final Repositorio repositorio;
    private final List<Comanda> comandas = new ArrayList<>();
    public ServicioPedidos(Repositorio repositorio) { this.repositorio = Objects.requireNonNull(repositorio); }
    public synchronized Resultado registrar(Solicitud s) {
        // TODO A2: coordinar reglas, repositorio y comanda; rechazar antes de guardar.
        throw new UnsupportedOperationException("PENDIENTE A2");
    }
    public Resultado consultar(String id) {
        // TODO A3: consultar a través del contrato y distinguir ID inexistente.
        throw new UnsupportedOperationException("PENDIENTE A3");
    }
    public synchronized List<Comanda> comandas() { return List.copyOf(comandas); }
}
