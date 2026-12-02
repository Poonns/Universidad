package es.uv.is2.cafe.tuberia;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class Filtros {
    private Filtros() { }
    public static Contexto validar(Contexto c) { Reglas.validar(c.solicitud());return c; }
    public static Contexto precios(Contexto c) {
        // TODO E1: incorporar precios del catálogo sin efectos.
        throw new UnsupportedOperationException("PENDIENTE E1");
    }
    public static Contexto subtotal(Contexto c) {
        // TODO E2: calcular subtotal a partir de las líneas con precio.
        throw new UnsupportedOperationException("PENDIENTE E2");
    }
    public static Contexto descuento(Contexto c) {
        // TODO E3: aplicar la regla de estudiante sobre el subtotal.
        throw new UnsupportedOperationException("PENDIENTE E3");
    }
    public static Contexto envase(Contexto c) {
        // TODO E4: aplicar el recargo opcional sin alterar el descuento.
        throw new UnsupportedOperationException("PENDIENTE E4");
    }
    public static Contexto resultado(Contexto c) {
        return new Contexto(c.solicitud(),c.lineas(),c.subtotal(),c.descuento(),c.recargo(),new Calculo(c.lineas(),c.subtotal(),c.descuento(),c.recargo(),c.subtotal()-c.descuento()+c.recargo()));
    }
    public static Tuberia componer(boolean conEnvase) {
        // TODO E5: componer las etapas en orden e insertar envase si se solicita.
        return new Tuberia(List.of(new Tuberia.Etapa("validar",Filtros::validar),new Tuberia.Etapa("resultado",Filtros::resultado)));
    }
}
