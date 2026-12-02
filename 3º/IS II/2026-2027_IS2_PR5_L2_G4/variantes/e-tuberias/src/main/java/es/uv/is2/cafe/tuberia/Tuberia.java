package es.uv.is2.cafe.tuberia;
import java.util.*;
/** Ejecuta transformaciones; una excepción de validación corta el recorrido. */
public final class Tuberia {
    public record Etapa(String nombre,Filtro filtro) { }
    public record Resultado(Contexto contexto,String rechazo,List<String> traza) {
        public Resultado { traza=List.copyOf(traza); }
        public boolean aceptado() { return rechazo==null; }
    }
    private final List<Etapa> etapas;
    public Tuberia(List<Etapa> etapas) { this.etapas=List.copyOf(etapas); }
    public Resultado ejecutar(Contexto entrada) {
        List<String> traza=new ArrayList<>();Contexto actual=entrada;
        for (Etapa etapa:etapas) {
            traza.add(etapa.nombre());
            try { actual=etapa.filtro().aplicar(actual); }
            catch (IllegalArgumentException e) { return new Resultado(null,e.getMessage(),traza); }
        }
        return new Resultado(actual,null,traza);
    }
}
