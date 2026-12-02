package es.uv.is2.cafe.transporte;
import com.sun.net.httpserver.*;
import java.net.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cafeteria;
import es.uv.is2.cafe.soporte.Json;
public final class ServidorPedidos implements AutoCloseable {
    private final HttpServer servidor;
    private final Cafeteria cafe;
    private final java.util.function.Function<String,Object> reenviar;
    public ServidorPedidos(int puerto, Cafeteria cafe) throws IOException { this(puerto,cafe,null); }
    public ServidorPedidos(int puerto, Cafeteria cafe, java.util.function.Function<String,Object> reenviar) throws IOException {
        this.cafe = cafe; this.reenviar = reenviar;
        servidor = HttpServer.create(new InetSocketAddress("127.0.0.1",puerto),0);
        servidor.createContext("/",this::atender);
        servidor.start();
    }
    public URI uri() { return URI.create("http://127.0.0.1:"+servidor.getAddress().getPort()); }
    private void atender(HttpExchange x) throws IOException {
        try {
            String ruta = x.getRequestURI().getPath();
            String metodo = x.getRequestMethod();
            if (ruta.equals("/salud") && metodo.equals("GET")) { responder(x,200,Map.of("listo",true)); return; }
            if (ruta.equals("/pedidos") && metodo.equals("POST")) {
                alta(x); return;
            }
            if (ruta.matches("/pedidos/[^/]+/enviar") && metodo.equals("POST") && reenviar != null) {
                responder(x,200,reenviar.apply(ruta.split("/")[2])); return;
            }
            if (ruta.matches("/pedidos/[^/]+") && metodo.equals("GET")) {
                consulta(x,ruta.substring("/pedidos/".length())); return;
            }
            if (ruta.equals("/comandas") && metodo.equals("GET")) { responder(x,200,cafe.comandas()); return; }
            responder(x,404,Map.of("error","Ruta no encontrada"));
        } catch (IllegalArgumentException e) { responder(x,400,Map.of("error",e.getMessage())); }
        catch (NoSuchElementException e) { responder(x,404,Map.of("error",e.getMessage())); }
        catch (NoDisponible e) { responder(x,503,Map.of("error",e.getMessage())); }
        catch (RuntimeException e) { responder(x,500,Map.of("error",e.getMessage() == null ? "Fallo interno" : e.getMessage())); }
        finally { x.close(); }
    }
    private void alta(HttpExchange x) throws IOException {
        String json = new String(
            x.getRequestBody().readAllBytes(),
            StandardCharsets.UTF_8
        );

        var solicitud = Json.solicitud(json);
        var resultado = cafe.registrar(solicitud);

        responder(x, 201, resultado);
    }
    private void consulta(HttpExchange x, String id) throws IOException {
        var resultado = cafe.consultar(id);
        responder(x, 200, resultado);
    }
    private static void responder(HttpExchange x,int codigo,Object valor) throws IOException {
        byte[] datos = Json.escribir(valor).getBytes(StandardCharsets.UTF_8);
        x.getResponseHeaders().set("Content-Type","application/json; charset=utf-8");
        x.sendResponseHeaders(codigo,datos.length);
        x.getResponseBody().write(datos);
    }
    public void close() { servidor.stop(0); }
}
