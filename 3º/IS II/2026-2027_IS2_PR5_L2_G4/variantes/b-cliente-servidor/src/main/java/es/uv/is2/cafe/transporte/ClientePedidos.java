package es.uv.is2.cafe.transporte;
import java.net.*;
import java.net.http.*;
import java.io.*;
import java.time.Duration;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cafeteria;
import es.uv.is2.cafe.soporte.Json;
import com.google.gson.JsonObject;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class ClientePedidos implements Cafeteria, AutoCloseable {
    private final URI base;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(2)).build();
    public ClientePedidos(URI base) { this.base = base; }
    public Resultado registrar(Solicitud s) { return Json.GSON.fromJson(pedir("POST","/pedidos",Json.escribir(s)),Resultado.class); }
    public Resultado consultar(String id) { return Json.GSON.fromJson(pedir("GET","/pedidos/"+id,""),Resultado.class); }
    public List<Comanda> comandas() { return List.of(Json.GSON.fromJson(pedir("GET","/comandas",""),Comanda[].class)); }
    private String pedir(String metodo,String ruta,String cuerpo) {
        HttpRequest req = HttpRequest.newBuilder(base.resolve(ruta)).timeout(Duration.ofSeconds(2))
            .header("Content-Type","application/json").method(metodo,HttpRequest.BodyPublishers.ofString(cuerpo)).build();
        try {
            HttpResponse<String> r = http.send(req,HttpResponse.BodyHandlers.ofString());
            return interpretar(r.statusCode(),r.body());
        } catch (IOException e) { throw new NoDisponible("Sin comunicación; si se envió un alta, su resultado puede ser desconocido",e); }
        catch (InterruptedException e) { Thread.currentThread().interrupt(); throw new NoDisponible("Comunicación interrumpida",e); }
    }
    private String interpretar(int codigo, String cuerpo) {
        if (codigo == 200 || codigo == 201) {
            return cuerpo;
        }

        String mensaje = "Error HTTP " + codigo;

        try {
            JsonObject error = Json.GSON.fromJson(cuerpo, JsonObject.class);

            if (error != null && error.has("error")) {
                mensaje = error.get("error").getAsString();
            }
        } catch (RuntimeException e) {
            //si la respuesta no es valida mantenemos el mensaje generico
        }

        if (codigo == 400) {
            throw new IllegalArgumentException(mensaje);
        }

        if (codigo == 404) {
            throw new NoSuchElementException(mensaje);
        }

        throw new NoDisponible("Fallo del servidor: " + mensaje);
    }
    public void close() { http.close(); }
}
