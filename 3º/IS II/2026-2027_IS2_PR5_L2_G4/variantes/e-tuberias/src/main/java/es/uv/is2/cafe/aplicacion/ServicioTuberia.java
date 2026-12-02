package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import es.uv.is2.cafe.tuberia.*;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class ServicioTuberia implements Cafeteria {
    private final Repositorio repositorio;
    private final Tuberia tuberia;
    private final List<Comanda> comandas=new ArrayList<>();
    private List<String> ultimaTraza=List.of();
    public ServicioTuberia(Repositorio r,Tuberia t) { repositorio=r;tuberia=t; }
    public synchronized Resultado registrar(Solicitud s) {
        var r=tuberia.ejecutar(Contexto.entrada(s));ultimaTraza=r.traza();
        if (!r.aceptado()) throw new IllegalArgumentException(r.rechazo());
        Pedido p=Reglas.pedido(r.contexto().calculo());
        repositorio.guardar(new Registro(p,"ENVIADA"));comandas.add(Reglas.comanda(p));
        return new Resultado(p,"ENVIADA",List.of());
    }
    public Resultado consultar(String id) {
        Registro r=repositorio.buscar(id).orElseThrow(() -> new NoSuchElementException("Pedido no encontrado"));
        return new Resultado(r.pedido(),r.entrega(),List.of());
    }
    public synchronized List<Comanda> comandas() { return List.copyOf(comandas); }
    public List<String> ultimaTraza() { return ultimaTraza; }
}
