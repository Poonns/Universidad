package es.uv.is2.cafe;
import java.util.List;
import es.uv.is2.cafe.aplicacion.*;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.eventos.*;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class Composicion implements Cafeteria {
    public final BusLocal bus=new BusLocal();
    public final Consumidores.Comandas cocina;
    public final Consumidores.Estadisticas estadisticas=new Consumidores.Estadisticas();
    public final Consumidores.Avisos avisos=new Consumidores.Avisos();
    private final ServicioEventos servicio;
    public Composicion(boolean fallar) {
        cocina=new Consumidores.Comandas(fallar);
        // TODO D2: suscribir comandas, estadísticas y avisos en el arranque.
        servicio=new ServicioEventos(new RepositorioMemoria(),bus);
    }
    public Resultado registrar(Solicitud s) { return servicio.registrar(s); }
    public Resultado consultar(String id) { return servicio.consultar(id); }
    public List<Comanda> comandas() { return cocina.datos(); }
}
