package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;
import java.net.*;
import java.net.http.*;
import java.time.Duration;
import es.uv.is2.cafe.aplicacion.ServicioPedidos;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.transporte.*;
class ClienteServidorAceptacionTest {
    @Test void dosClientesCompartenEstadoYCaidaNoEsRechazo() throws Exception {
        var servidor=new ServidorPedidos(0,new ServicioPedidos(new RepositorioMemoria()));
        try (servidor;var a=new ClientePedidos(servidor.uri());var b=new ClientePedidos(servidor.uri())) {
            var p=assertDoesNotThrow(() -> a.registrar(ContratoComun.t2())).pedido();
            assertEquals(p,assertDoesNotThrow(() -> b.consultar(p.id())).pedido());
            servidor.close();
            assertTimeoutPreemptively(Duration.ofSeconds(4),() -> assertThrows(NoDisponible.class,() -> b.consultar(p.id())));
        }
    }
    @Test void peticionManipuladaNoImponePreciosYJsonInvalidoDa400() throws Exception {
        var repo=new RepositorioMemoria();var servicio=new ServicioPedidos(repo);
        try(var servidor=new ServidorPedidos(0,servicio);var http=HttpClient.newHttpClient()) {
            String valido="{\"tipo\":\"NORMAL\",\"lineas\":[{\"codigo\":\"CAFE\",\"cantidad\":1,\"precio\":1}],\"total\":1}";
            var r=post(http,servidor.uri(),valido);assertEquals(201,r.statusCode());assertTrue(r.body().contains("\"total\":150"));
            for(String invalido:new String[]{"{", "null", "{\"tipo\":\"NORMAL\",\"lineas\":[{\"codigo\":\"CAFE\",\"cantidad\":1.5}]}","{\"tipo\":\"NORMAL\",\"lineas\":[{\"codigo\":\"CAFE\",\"cantidad\":\"1\"}]}"}) assertEquals(400,post(http,servidor.uri(),invalido).statusCode());
            assertEquals(1,repo.todos().size());assertEquals(1,servicio.comandas().size());
        }
    }
    @Test void servidorLentoTieneEsperaAcotada() throws Exception {
        var s=com.sun.net.httpserver.HttpServer.create(new InetSocketAddress("127.0.0.1",0),0);
        var executor=java.util.concurrent.Executors.newSingleThreadExecutor();s.setExecutor(executor);
        s.createContext("/",x -> {try {Thread.sleep(5000);} catch(InterruptedException e){Thread.currentThread().interrupt();} finally{x.close();}});s.start();
        try(var c=new ClientePedidos(URI.create("http://127.0.0.1:"+s.getAddress().getPort()))) {
            assertTimeoutPreemptively(Duration.ofSeconds(4),() -> assertThrows(NoDisponible.class,() -> c.consultar("x")));
        } finally {s.stop(0);executor.shutdownNow();}
    }
    private HttpResponse<String> post(HttpClient c,URI base,String json) throws Exception {
        return c.send(HttpRequest.newBuilder(base.resolve("/pedidos")).timeout(Duration.ofSeconds(3)).POST(HttpRequest.BodyPublishers.ofString(json)).build(),HttpResponse.BodyHandlers.ofString());
    }
}
