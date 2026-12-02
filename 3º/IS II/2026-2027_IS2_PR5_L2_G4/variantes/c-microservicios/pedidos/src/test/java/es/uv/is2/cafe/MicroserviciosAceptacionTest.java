package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.io.TempDir;
import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import es.uv.is2.cafe.aplicacion.CoordinadorPedidos;
import es.uv.is2.cafe.infraestructura.*;
import es.uv.is2.cafe.transporte.*;
class MicroserviciosAceptacionTest {
    @TempDir Path tmp;
    @Test void pendienteSeRecuperaTrasReinicioDePedidos() {
        var cocina=new CocinaDoble();cocina.caida=true;Path archivo=tmp.resolve("pedidos.json");
        var inicial=new CoordinadorPedidos(new RepositorioFichero(archivo),cocina);
        var r=assertDoesNotThrow(() -> inicial.registrar(ContratoComun.t2()));assertEquals("PENDIENTE",r.entrega());assertEquals(900,r.pedido().total());
        var siguiente=new CoordinadorPedidos(new RepositorioFichero(archivo),cocina);
        assertEquals("PENDIENTE",siguiente.consultar(r.pedido().id()).entrega());
        assertThrows(NoDisponible.class,() -> siguiente.enviar(r.pedido().id()));
        cocina.caida=false;assertEquals("ENVIADA",siguiente.enviar(r.pedido().id()).entrega());
        siguiente.enviar(r.pedido().id());assertEquals(1,cocina.datos.size());
    }
    @Test void perdidaDeRespuestaNoDuplicaComanda() {
        var cocina=new CocinaDoble();cocina.perderRespuesta=true;
        var s=new CoordinadorPedidos(new RepositorioMemoria(),cocina);
        var r=assertDoesNotThrow(() -> s.registrar(ContratoComun.t2()));assertEquals("PENDIENTE",r.entrega());assertEquals(1,cocina.datos.size());
        assertEquals("ENVIADA",s.enviar(r.pedido().id()).entrega());assertEquals(1,cocina.datos.size());
    }
    @Test void rechazoNoGuardaPedidoNiLlamaCocina() {
        var repo=new RepositorioMemoria();var cocina=new CocinaDoble();var s=new CoordinadorPedidos(repo,cocina);
        assertThrows(IllegalArgumentException.class,() -> s.registrar(null));assertTrue(repo.todos().isEmpty());assertTrue(cocina.datos.isEmpty());
    }
    @Test void reenvioHttpDevuelve503Y404() throws Exception {
        var cocina=new CocinaDoble();cocina.caida=true;var s=new CoordinadorPedidos(new RepositorioMemoria(),cocina);
        var r=assertDoesNotThrow(() -> s.registrar(ContratoComun.t2()));
        try(var servidor=new ServidorPedidos(0,s,s::enviar);var http=java.net.http.HttpClient.newHttpClient()) {
            for(var par:java.util.Map.of(r.pedido().id(),503,"inexistente",404).entrySet()) {
                var req=java.net.http.HttpRequest.newBuilder(servidor.uri().resolve("/pedidos/"+par.getKey()+"/enviar")).POST(java.net.http.HttpRequest.BodyPublishers.noBody()).build();
                assertEquals(par.getValue(),http.send(req,java.net.http.HttpResponse.BodyHandlers.ofString()).statusCode());
            }
        }
    }
}
