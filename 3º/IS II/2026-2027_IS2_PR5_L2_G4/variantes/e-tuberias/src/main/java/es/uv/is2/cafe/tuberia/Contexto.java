package es.uv.is2.cafe.tuberia;
import java.util.List;
import static es.uv.is2.cafe.dominio.Modelo.*;
public record Contexto(Solicitud solicitud,List<LineaPrecio> lineas,int subtotal,int descuento,int recargo,Calculo calculo) {
    public Contexto { lineas=List.copyOf(lineas); }
    public static Contexto entrada(Solicitud s) { return new Contexto(s,List.of(),0,0,0,null); }
}
