package es.uv.is2.cafe.eventos;
import java.util.*;
import java.util.function.Consumer;
/** Síncrono y sin persistencia. Un fallo no impide intentar el siguiente consumidor. */
public final class BusLocal implements Publicador {
    private record Suscripcion(String nombre,Consumer<PedidoConfirmado> consumidor) { }
    private final List<Suscripcion> suscripciones=new ArrayList<>();
    private final List<String> fallos=new ArrayList<>();
    public void suscribir(String nombre,Consumer<PedidoConfirmado> consumidor) { suscripciones.add(new Suscripcion(nombre,consumidor)); }
    public List<String> publicar(PedidoConfirmado evento) {
        List<String> actuales=new ArrayList<>();
        for (Suscripcion s:List.copyOf(suscripciones)) {
            try { s.consumidor().accept(evento); }
            catch (RuntimeException e) {
                String fallo=s.nombre()+" pedido="+evento.pedido().id()+": "+e.getMessage();
                fallos.add(fallo);actuales.add(fallo);
            }
        }
        return List.copyOf(actuales);
    }
    public List<String> fallos() { return List.copyOf(fallos); }
}
