package es.uv.is2.cafe;
import java.net.URI;
import es.uv.is2.cafe.aplicacion.ServicioPedidos;
import es.uv.is2.cafe.infraestructura.RepositorioMemoria;
import es.uv.is2.cafe.soporte.Consola;
import es.uv.is2.cafe.transporte.*;
public final class Main {
    public static void main(String[] args) throws Exception {
        if (args.length > 0 && args[0].equals("servidor")) {
            ServidorPedidos servidor = new ServidorPedidos(args.length>1 ? Integer.parseInt(args[1]):18081,new ServicioPedidos(new RepositorioMemoria()));
            Runtime.getRuntime().addShutdownHook(new Thread(servidor::close));
            System.out.println("LISTO "+servidor.uri());
        } else {
            try (ClientePedidos cliente = new ClientePedidos(URI.create(args.length>1?args[1]:"http://127.0.0.1:18081"))) { Consola.ejecutar(cliente); }
        }
    }
}
