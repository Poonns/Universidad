package es.uv.is2.cafe;
    import org.junit.jupiter.api.*;
    import es.uv.is2.cafe.aplicacion.ServicioPedidos;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.transporte.*;
    class ContratoAceptacionTest extends ContratoComun {
        ServidorPedidos servidor;ClientePedidos cliente;
@AfterEach void cerrar(){ if(cliente!=null) cliente.close();if(servidor!=null) servidor.close(); }
        @BeforeEach void preparar() throws Exception { servidor=new ServidorPedidos(0,new ServicioPedidos(new RepositorioMemoria()));cliente=new ClientePedidos(servidor.uri());app=cliente; }
    }
