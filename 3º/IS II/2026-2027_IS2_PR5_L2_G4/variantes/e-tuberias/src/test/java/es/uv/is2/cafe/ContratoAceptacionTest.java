package es.uv.is2.cafe;
    import org.junit.jupiter.api.*;
    import es.uv.is2.cafe.aplicacion.ServicioTuberia;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.tuberia.Filtros;
    class ContratoAceptacionTest extends ContratoComun {

        @BeforeEach void preparar() throws Exception { app=new ServicioTuberia(new RepositorioMemoria(),Filtros.componer(true)); }
    }
