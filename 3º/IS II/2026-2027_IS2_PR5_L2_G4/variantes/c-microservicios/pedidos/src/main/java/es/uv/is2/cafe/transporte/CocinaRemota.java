package es.uv.is2.cafe.transporte;
import java.net.*;
import java.net.http.*;
import java.time.Duration;
import java.io.*;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cocina;
import es.uv.is2.cafe.soporte.Json;
import es.uv.is2.cafe.dominio.Modelo.Comanda;
public final class CocinaRemota implements Cocina, AutoCloseable {
    private final URI base;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(2)).build();
    public CocinaRemota(URI base) { this.base=base; }
    public void entregar(Comanda c) { pedir("PUT","/comandas/"+c.idPedido(),Json.escribir(c)); }
    public List<Comanda> listar() { return List.of(Json.GSON.fromJson(pedir("GET","/comandas",""),Comanda[].class)); }
    private String pedir(String metodo,String ruta,String cuerpo) {
        try {
            var req=HttpRequest.newBuilder(base.resolve(ruta)).timeout(Duration.ofSeconds(2)).header("Content-Type","application/json")
                .method(metodo,HttpRequest.BodyPublishers.ofString(cuerpo)).build();
            var r=http.send(req,HttpResponse.BodyHandlers.ofString());
            if (r.statusCode()!=200 && r.statusCode()!=201) throw new NoDisponible("Cocina respondió "+r.statusCode()+": "+r.body());
            return r.body();
        } catch (IOException e) { throw new NoDisponible("Cocina no disponible",e); }
        catch (InterruptedException e) { Thread.currentThread().interrupt();throw new NoDisponible("Entrega interrumpida",e); }
    }
    public void close() { http.close(); }
}
