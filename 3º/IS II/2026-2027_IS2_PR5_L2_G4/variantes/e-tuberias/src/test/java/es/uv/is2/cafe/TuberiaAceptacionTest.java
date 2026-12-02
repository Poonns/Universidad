package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;
import java.util.*;
import es.uv.is2.cafe.aplicacion.ServicioTuberia;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.tuberia.*;
import static es.uv.is2.cafe.dominio.Modelo.*;
class TuberiaAceptacionTest {
    @Test void envaseEsPosteriorAlDescuento() {
        var s=new ServicioTuberia(new RepositorioMemoria(),Filtros.componer(true));
        assertEquals(900,assertDoesNotThrow(() -> s.registrar(ContratoComun.t2())).pedido().total());
        var r=assertDoesNotThrow(() -> s.registrar(new Solicitud("ESTUDIANTE",ContratoComun.t2().lineas(),true)));
        assertEquals(950,r.pedido().total());assertEquals(50,r.pedido().recargo());assertEquals(100,r.pedido().descuento());
        assertEquals(List.of("validar","precios","subtotal","descuento","envase","resultado"),s.ultimaTraza());
    }
    @Test void envaseNoActivaDescuento() {
        var s=new ServicioTuberia(new RepositorioMemoria(),Filtros.componer(true));
        var p=assertDoesNotThrow(() -> s.registrar(new Solicitud("ESTUDIANTE",List.of(new Linea("BOCADILLO",1),new Linea("FRUTA",5)),true))).pedido();
        assertEquals(850,p.subtotal());assertEquals(0,p.descuento());assertEquals(900,p.total());
        var limite=assertDoesNotThrow(() -> s.registrar(new Solicitud("ESTUDIANTE",List.of(new Linea("CAFE",4),new Linea("BOCADILLO",1)),true))).pedido();
        assertEquals(950,limite.subtotal());assertEquals(0,limite.descuento());assertEquals(1000,limite.total());
    }
    @Test void rechazoDetieneTuberiaSinEfectos() {
        var repo=new RepositorioMemoria();var s=new ServicioTuberia(repo,Filtros.componer(true));
        assertThrows(IllegalArgumentException.class,() -> s.registrar(new Solicitud("NORMAL",List.of(new Linea("CAFE",0)),false)));
        assertEquals(List.of("validar"),s.ultimaTraza());assertTrue(repo.todos().isEmpty());assertTrue(s.comandas().isEmpty());
    }
    @Test void etapaNuevaNoRequiereEditarEjecutorNiFiltros() {
        var etapas=List.of(new Tuberia.Etapa("validar",Filtros::validar),new Tuberia.Etapa("rechazo-intermedio",c -> {throw new IllegalArgumentException("Parada de prueba");}),new Tuberia.Etapa("no-debe-ejecutarse",c -> {fail("El rechazo debe detener la tubería");return c;}));
        var repo=new RepositorioMemoria();var s=new ServicioTuberia(repo,new Tuberia(etapas));
        assertThrows(IllegalArgumentException.class,() -> s.registrar(ContratoComun.t2()));assertEquals(List.of("validar","rechazo-intermedio"),s.ultimaTraza());assertTrue(repo.todos().isEmpty());assertTrue(s.comandas().isEmpty());
    }
}
