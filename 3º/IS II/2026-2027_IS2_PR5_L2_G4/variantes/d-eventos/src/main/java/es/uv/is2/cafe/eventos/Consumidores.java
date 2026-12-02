package es.uv.is2.cafe.eventos;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import es.uv.is2.cafe.dominio.Modelo.Comanda;
public final class Consumidores {
    private Consumidores() { }
    public static final class Comandas {
        private final List<Comanda> datos=new ArrayList<>();
        private final boolean fallar;
        public Comandas(boolean fallar) { this.fallar=fallar; }
        public void aceptar(PedidoConfirmado e) {
            if (fallar) throw new IllegalStateException("Fallo de cocina simulado");
            datos.add(Reglas.comanda(e.pedido()));
        }
        public List<Comanda> datos() { return List.copyOf(datos); }
    }
    public static final class Estadisticas {
        private int pedidos,total;
        public void aceptar(PedidoConfirmado e) { pedidos++;total+=e.pedido().total(); }
        public int pedidos() { return pedidos; }
        public int total() { return total; }
    }
    public static final class Avisos {
        private final List<String> mensajes=new ArrayList<>();
        public void aceptar(PedidoConfirmado e) {
            // TODO D3: añadir un aviso con el ID y el total del pedido confirmado.
            throw new UnsupportedOperationException("PENDIENTE D3");
        }
        public List<String> mensajes() { return List.copyOf(mensajes); }
    }
}
