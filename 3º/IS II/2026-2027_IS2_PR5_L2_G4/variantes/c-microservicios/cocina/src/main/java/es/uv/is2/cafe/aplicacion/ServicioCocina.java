package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.infraestructura.AlmacenComandas;
import es.uv.is2.cafe.dominio.Comanda;
public final class ServicioCocina {
    private final AlmacenComandas almacen;
    public ServicioCocina(AlmacenComandas a) { almacen=a; }
    public synchronized int recibir(String id,Comanda nueva) {
        // TODO C3: validar ID, deduplicar contenido y devolver 201, 200 o 409.
        throw new UnsupportedOperationException("PENDIENTE C3");
    }
    public List<Comanda> listar() { return almacen.todas(); }
}
