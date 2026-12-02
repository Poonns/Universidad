package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;
import es.uv.is2.cafe.eventos.*;
import es.uv.is2.cafe.aplicacion.ServicioEventos;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
class EventosAceptacionTest {
    @Test void falloCocinaNoBloqueaEstadisticasNiAvisos() {
        var app=new Composicion(true);var r=assertDoesNotThrow(() -> app.registrar(ContratoComun.t2()));
        assertEquals(900,app.consultar(r.pedido().id()).pedido().total());assertTrue(app.comandas().isEmpty());
        assertEquals("EFECTOS_PENDIENTES",r.entrega());assertEquals(1,app.estadisticas.pedidos());assertEquals(900,app.estadisticas.total());
        assertEquals(1,app.avisos.mensajes().size());assertTrue(app.bus.fallos().getFirst().contains(r.pedido().id()));
    }
    @Test void rechazoNoPublicaNiGuarda() {
        var repo=new RepositorioMemoria();var eventos=new java.util.ArrayList<PedidoConfirmado>();
        var servicio=new ServicioEventos(repo,e -> {eventos.add(e);return java.util.List.of();});
        assertThrows(IllegalArgumentException.class,() -> servicio.registrar(null));assertTrue(eventos.isEmpty());assertTrue(repo.todos().isEmpty());
    }
    @Test void eventoSePublicaDespuesDeGuardar() {
        var repo=new RepositorioMemoria();var recibidos=new java.util.ArrayList<PedidoConfirmado>();
        var s=new ServicioEventos(repo,e -> {assertTrue(repo.buscar(e.pedido().id()).isPresent());recibidos.add(e);return java.util.List.of();});
        var r=assertDoesNotThrow(() -> s.registrar(ContratoComun.t2()));assertEquals(r.pedido(),recibidos.getFirst().pedido());
        assertThrows(UnsupportedOperationException.class,() -> recibidos.getFirst().pedido().lineas().clear());
    }
    @Test void consumidorNuevoSoloRequiereSuscripcion() {
        var app=new Composicion(false);var ids=new java.util.ArrayList<String>();app.bus.suscribir("nuevo",e -> ids.add(e.pedido().id()));
        var r=assertDoesNotThrow(() -> app.registrar(ContratoComun.t2()));assertEquals(java.util.List.of(r.pedido().id()),ids);assertEquals(1,app.comandas().size());
    }
    @Test void ordenDeSuscripcionNoEsDependencia() {
        var bus=new BusLocal();var recibidos=new java.util.ArrayList<String>();
        bus.suscribir("antes",e -> recibidos.add("antes"));bus.suscribir("falla",e -> {throw new IllegalStateException("fallo");});bus.suscribir("despues",e -> recibidos.add("despues"));
        var s=new ServicioEventos(new RepositorioMemoria(),bus);assertDoesNotThrow(() -> s.registrar(ContratoComun.t2()));assertEquals(java.util.List.of("antes","despues"),recibidos);
    }
}
