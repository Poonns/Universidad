package es.uv.is2.cafe;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cafeteria;
import static es.uv.is2.cafe.dominio.Modelo.*;
abstract class ContratoComun {
    protected Cafeteria app;
    static Solicitud t2() { return new Solicitud("ESTUDIANTE",List.of(new Linea("CAFE",2),new Linea("BOCADILLO",2)),false); }
    @Test void T1_normal650() {
        var r=assertDoesNotThrow(() -> app.registrar(new Solicitud("NORMAL",List.of(new Linea("CAFE",2),new Linea("BOCADILLO",1)),false)));
        assertEquals(650,r.pedido().subtotal());assertEquals(0,r.pedido().descuento());assertEquals(650,r.pedido().total());
        assertEquals("CONFIRMADO",r.pedido().estado());assertEquals(1,app.comandas().size());
        assertEquals(r.pedido().id(),app.comandas().getFirst().idPedido());assertEquals(2,app.comandas().getFirst().lineas().getFirst().cantidad());
    }
    @Test void T2_umbral1000Descuenta100() {
        var r=assertDoesNotThrow(() -> app.registrar(t2()));
        assertEquals(1000,r.pedido().subtotal());assertEquals(100,r.pedido().descuento());assertEquals(900,r.pedido().total());
    }
    @Test void T3_debajoDelUmbral() {
        var r=assertDoesNotThrow(() -> app.registrar(new Solicitud("ESTUDIANTE",List.of(new Linea("BOCADILLO",1),new Linea("FRUTA",5)),false)));
        assertEquals(850,r.pedido().subtotal());assertEquals(0,r.pedido().descuento());assertEquals(850,r.pedido().total());
    }
    @Test void T4_limitesSinEfectos() {
        for(int n:List.of(0,6)) assertThrows(IllegalArgumentException.class,() -> app.registrar(new Solicitud("NORMAL",List.of(new Linea("CAFE",n)),false)));
        assertTrue(app.comandas().isEmpty());
    }
    @Test void T5_invalidasSinEfectos() {
        var invalidas=List.of(new Solicitud("NORMAL",List.of(new Linea("OTRO",1)),false),new Solicitud("NORMAL",List.of(new Linea("CAFE",1),new Linea("CAFE",1)),false),new Solicitud("NORMAL",List.of(),false),new Solicitud(null,List.of(new Linea("CAFE",1)),false));
        for(var s:invalidas) assertThrows(IllegalArgumentException.class,() -> app.registrar(s));
        assertTrue(app.comandas().isEmpty());
    }
    @Test void T6_consultaNoCreaYDesconocido() {
        var p=assertDoesNotThrow(() -> app.registrar(t2())).pedido();
        assertEquals(p,assertDoesNotThrow(() -> app.consultar(p.id())).pedido());
        assertThrows(NoSuchElementException.class,() -> app.consultar("inexistente"));
        assertEquals(1,app.comandas().size());
    }
    @Test void respuestaInmutableEIdentificadoresDistintos() {
        var a=assertDoesNotThrow(() -> app.registrar(t2())).pedido();
        var b=assertDoesNotThrow(() -> app.registrar(t2())).pedido();
        assertNotEquals(a.id(),b.id());
        assertThrows(UnsupportedOperationException.class,() -> a.lineas().clear());
        assertEquals(2,app.consultar(a.id()).pedido().lineas().size());
    }
    @Test void normalNoRecibeDescuentoEnUmbral() {
        var r=assertDoesNotThrow(() -> app.registrar(new Solicitud("NORMAL",t2().lineas(),false)));
        assertEquals(1000,r.pedido().total());assertEquals(0,r.pedido().descuento());
    }
    @Test void nullYCantidadAusenteSeRechazan() {
        assertThrows(IllegalArgumentException.class,() -> app.registrar(null));
        assertThrows(IllegalArgumentException.class,() -> app.registrar(new Solicitud("NORMAL",List.of(new Linea("CAFE",null)),false)));
        assertTrue(app.comandas().isEmpty());
    }
}
