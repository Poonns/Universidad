package es.uv.is2.cafe.transporte;
import com.sun.net.httpserver.*;
import com.google.gson.*;
import java.net.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import es.uv.is2.cafe.aplicacion.ServicioCocina;
import es.uv.is2.cafe.dominio.Comanda;
public final class ServidorCocina implements AutoCloseable {
    private final HttpServer servidor;
    private final Gson gson=new Gson();
    public ServidorCocina(int puerto,ServicioCocina cocina) throws IOException {
        servidor=HttpServer.create(new InetSocketAddress("127.0.0.1",puerto),0);
        servidor.createContext("/",x -> {
            try {
                String ruta=x.getRequestURI().getPath();String metodo=x.getRequestMethod();
                if (ruta.equals("/salud") && metodo.equals("GET")) responder(x,200,Map.of("listo",true));
                else if (ruta.equals("/comandas") && metodo.equals("GET")) responder(x,200,cocina.listar());
                else if (ruta.matches("/comandas/[^/]+") && metodo.equals("PUT")) {
                    Comanda c;
                    try { c=gson.fromJson(new String(x.getRequestBody().readAllBytes(),StandardCharsets.UTF_8),Comanda.class); }
                    catch (RuntimeException e) { throw new IllegalArgumentException("Comanda JSON inválida",e); }
                    int codigo=cocina.recibir(ruta.substring("/comandas/".length()),c);
                    responder(x,codigo,codigo==409?Map.of("error","ID existente con contenido distinto"):c);
                } else responder(x,404,Map.of("error","Ruta no encontrada"));
            } catch (IllegalArgumentException e) { responder(x,400,Map.of("error",e.getMessage())); }
            catch (RuntimeException e) { responder(x,500,Map.of("error",e.getMessage()==null?"Fallo interno":e.getMessage())); }
            finally { x.close(); }
        });
        servidor.start();
    }
    public URI uri() { return URI.create("http://127.0.0.1:"+servidor.getAddress().getPort()); }
    private void responder(HttpExchange x,int estado,Object valor) throws IOException {
        byte[] b=gson.toJson(valor).getBytes(StandardCharsets.UTF_8);
        x.getResponseHeaders().set("Content-Type","application/json; charset=utf-8");x.sendResponseHeaders(estado,b.length);x.getResponseBody().write(b);
    }
    public void close() { servidor.stop(0); }
}
