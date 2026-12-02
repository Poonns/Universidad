package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.io.TempDir;
import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import es.uv.is2.cafe.aplicacion.ServicioPedidos;
import es.uv.is2.cafe.infraestructura.*;
class CapasAceptacionTest {
    @TempDir Path tmp;
    @Test void ficheroConservaPedidoTrasRecrearServicio() {
        Path f=tmp.resolve("pedidos.json");
        var servicio=new ServicioPedidos(new RepositorioFichero(f));
        var p=assertDoesNotThrow(() -> servicio.registrar(ContratoComun.t2())).pedido();
        var reiniciado=new ServicioPedidos(new RepositorioFichero(f));
        assertEquals(p,assertDoesNotThrow(() -> reiniciado.consultar(p.id())).pedido());
        assertTrue(reiniciado.comandas().isEmpty(),"Consultar no regenera comandas");
    }
    @Test void rechazoNoEscribeEnFichero() {
        Path f=tmp.resolve("pedidos.json");var repo=new RepositorioFichero(f);var servicio=new ServicioPedidos(repo);
        assertThrows(IllegalArgumentException.class,() -> servicio.registrar(null));
        assertTrue(repo.todos().isEmpty());assertFalse(Files.exists(f));
    }
    @Test void cambiarAdaptadorMantieneContrato() {
        var memoria=new ServicioPedidos(new RepositorioMemoria());var fichero=new ServicioPedidos(new RepositorioFichero(tmp.resolve("p.json")));
        assertEquals(assertDoesNotThrow(() -> memoria.registrar(ContratoComun.t2())).pedido().total(),assertDoesNotThrow(() -> fichero.registrar(ContratoComun.t2())).pedido().total());
    }
    @Test void dominioSinDependenciasExternas() throws Exception {
        String bin=System.getProperty("os.name").toLowerCase().contains("win")?"jdeps.exe":"jdeps";
        var proceso=new ProcessBuilder(Path.of(System.getProperty("java.home"),"bin",bin).toString(),"--ignore-missing-deps","-verbose:class","target/classes").redirectErrorStream(true).start();
        String salida=new String(proceso.getInputStream().readAllBytes(),java.nio.charset.StandardCharsets.UTF_8);
        assertEquals(0,proceso.waitFor(),salida);
        var prohibidas=salida.lines().filter(l -> l.trim().startsWith("es.uv.is2.cafe.dominio.") && (l.contains("-> es.uv.is2.cafe.infraestructura.") || l.contains("-> es.uv.is2.cafe.aplicacion.") || l.contains("-> es.uv.is2.cafe.transporte.") || l.contains("-> es.uv.is2.cafe.soporte."))).toList();
        assertTrue(prohibidas.isEmpty(),"Dependencias prohibidas: "+prohibidas);
    }
}
