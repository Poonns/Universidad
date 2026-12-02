package es.uv.is2.cafe;
import es.uv.is2.cafe.aplicacion.ServicioTuberia;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.tuberia.Filtros;
import es.uv.is2.cafe.soporte.*;
public final class Main {
    public static void main(String[] args) {
        var servicio=new ServicioTuberia(new RepositorioMemoria(),Filtros.componer(true));
        Consola.ejecutar(servicio);System.out.println(Json.escribir(java.util.Map.of("ultimaTraza",servicio.ultimaTraza())));
    }
}
