package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import es.uv.is2.cafe.transporte.NoDisponible;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class CoordinadorPedidos implements Cafeteria {
    private final Repositorio repositorio;
    private final Cocina cocina;
    public CoordinadorPedidos(Repositorio r,Cocina c) { repositorio=r;cocina=c; }
    public synchronized Resultado registrar(Solicitud s) {
        // TODO C1: guardar pedido y entrega pendiente antes de intentar cocina.
        throw new UnsupportedOperationException("PENDIENTE C1");
    }
    public synchronized Resultado enviar(String id) {
        // TODO C2: enviar el mismo ID; marcar entregado solo tras respuesta satisfactoria.
        throw new UnsupportedOperationException("PENDIENTE C2");
    }
    public Resultado consultar(String id) {
        Registro r=repositorio.buscar(id).orElseThrow(() -> new NoSuchElementException("Pedido no encontrado"));
        return new Resultado(r.pedido(),r.entrega(),List.of());
    }
    public List<Comanda> comandas() { return cocina.listar(); }
}
