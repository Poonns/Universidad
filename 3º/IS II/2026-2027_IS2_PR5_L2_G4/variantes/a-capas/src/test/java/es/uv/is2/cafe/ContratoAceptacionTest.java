package es.uv.is2.cafe;
    import org.junit.jupiter.api.*;
    import es.uv.is2.cafe.aplicacion.ServicioPedidos;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
    class ContratoAceptacionTest extends ContratoComun {

        @BeforeEach void preparar() throws Exception { app=new ServicioPedidos(new RepositorioMemoria()); }
    }
