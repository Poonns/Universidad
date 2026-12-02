package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.io.TempDir;
import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import java.util.*;
import es.uv.is2.cafe.dominio.Comanda;
import es.uv.is2.cafe.aplicacion.ServicioCocina;
import es.uv.is2.cafe.infraestructura.AlmacenComandas;
import es.uv.is2.cafe.transporte.ServidorCocina;
class CocinaAceptacionTest {
    @TempDir Path tmp;
    @Test void repeticionConflictoYReinicio() {
        Path f=tmp.resolve("cocina.json");var s=new ServicioCocina(new AlmacenComandas(f));
        var c=new Comanda("p1",List.of(new Comanda.Linea("CAFE",2)));
        assertEquals(201,assertDoesNotThrow(() -> s.recibir("p1",c)));
        assertEquals(200,s.recibir("p1",c));assertEquals(409,s.recibir("p1",new Comanda("p1",List.of(new Comanda.Linea("CAFE",3)))));
        var reinicio=new ServicioCocina(new AlmacenComandas(f));assertEquals(List.of(c),reinicio.listar());assertEquals(200,reinicio.recibir("p1",c));
    }
    @Test void rutaDebeCoincidirConIdentificador() {
        var s=new ServicioCocina(new AlmacenComandas(tmp.resolve("c.json")));
        assertThrows(IllegalArgumentException.class,() -> s.recibir("otro",new Comanda("p1",List.of(new Comanda.Linea("CAFE",1)))));
        assertTrue(s.listar().isEmpty());
    }
    @Test void contratoHttpReal() throws Exception {
        var servicio=new ServicioCocina(new AlmacenComandas(tmp.resolve("c.json")));
        try(var servidor=new ServidorCocina(0,servicio);var http=java.net.http.HttpClient.newHttpClient()) {
            String json="{\"idPedido\":\"p1\",\"lineas\":[{\"codigo\":\"CAFE\",\"cantidad\":2}]}";
            for(int esperado:new int[]{201,200}) {
                var req=java.net.http.HttpRequest.newBuilder(servidor.uri().resolve("/comandas/p1")).PUT(java.net.http.HttpRequest.BodyPublishers.ofString(json)).build();
                assertEquals(esperado,http.send(req,java.net.http.HttpResponse.BodyHandlers.ofString()).statusCode());
            }
        }
    }
}
