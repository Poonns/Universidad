package es.uv.is2.cafe;
import java.net.URI;
import java.nio.file.Path;
import es.uv.is2.cafe.aplicacion.CoordinadorPedidos;
import es.uv.is2.cafe.infraestructura.RepositorioFichero;
import es.uv.is2.cafe.soporte.Consola;
import es.uv.is2.cafe.transporte.*;
public final class Main {
    public static void main(String[] args) throws Exception {
        if (args.length>0 && args[0].equals("cliente")) {
            try (var c=new ClientePedidos(URI.create(args.length>1?args[1]:"http://127.0.0.1:18082"))) { Consola.ejecutar(c); }
        } else {
            int puerto=args.length>1?Integer.parseInt(args[1]):18082;
            var cocina=new CocinaRemota(URI.create(args.length>2?args[2]:"http://127.0.0.1:18083"));
            var servicio=new CoordinadorPedidos(new RepositorioFichero(Path.of(args.length>3?args[3]:"datos/pedidos.json")),cocina);
            var servidor=new ServidorPedidos(puerto,servicio,servicio::enviar);
            Runtime.getRuntime().addShutdownHook(new Thread(() -> {servidor.close();cocina.close();}));
            System.out.println("LISTO "+servidor.uri());
        }
    }
}
