package es.uv.is2.cafe;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cocina;
import es.uv.is2.cafe.transporte.NoDisponible;
import es.uv.is2.cafe.dominio.Modelo.Comanda;
/** Doble de prueba de unidad; la verificación docente también arranca cocina real. */
final class CocinaDoble implements Cocina {
    final Map<String,Comanda> datos=new LinkedHashMap<>();boolean caida,perderRespuesta;
    public void entregar(Comanda c) {
        if(caida) throw new NoDisponible("Caída simulada");
        Comanda previa=datos.putIfAbsent(c.idPedido(),c);
        if(previa!=null && !previa.equals(c)) throw new NoDisponible("Conflicto");
        if(perderRespuesta) {perderRespuesta=false;throw new NoDisponible("Respuesta perdida");}
    }
    public List<Comanda> listar() { return List.copyOf(datos.values()); }
}
