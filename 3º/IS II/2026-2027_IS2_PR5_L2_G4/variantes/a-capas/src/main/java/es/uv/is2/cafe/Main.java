package es.uv.is2.cafe;
    import es.uv.is2.cafe.soporte.Consola;
    import es.uv.is2.cafe.aplicacion.ServicioPedidos;
import es.uv.is2.cafe.infraestructura.*;
    public final class Main {
        public static void main(String[] args) { Consola.ejecutar(new ServicioPedidos(args.length == 0 ? new RepositorioMemoria() : new RepositorioFichero(java.nio.file.Path.of(args[0])))); }
    }
