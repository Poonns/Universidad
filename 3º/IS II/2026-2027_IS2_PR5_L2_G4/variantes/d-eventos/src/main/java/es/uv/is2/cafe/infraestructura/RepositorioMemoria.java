package es.uv.is2.cafe.infraestructura;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Repositorio;
import es.uv.is2.cafe.dominio.Modelo.Registro;
public final class RepositorioMemoria implements Repositorio {
    private final Map<String,Registro> registros = new LinkedHashMap<>();
    public synchronized void guardar(Registro r) { registros.put(r.pedido().id(),r); }
    public synchronized Optional<Registro> buscar(String id) { return Optional.ofNullable(registros.get(id)); }
    public synchronized List<Registro> todos() { return List.copyOf(registros.values()); }
}
