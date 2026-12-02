package es.uv.is2.cafe;
import java.nio.file.Path;
import es.uv.is2.cafe.aplicacion.ServicioCocina;
import es.uv.is2.cafe.infraestructura.AlmacenComandas;
import es.uv.is2.cafe.transporte.ServidorCocina;
public final class Main {
    public static void main(String[] args) throws Exception {
        var s=new ServidorCocina(args.length>0?Integer.parseInt(args[0]):18083,new ServicioCocina(new AlmacenComandas(Path.of(args.length>1?args[1]:"datos/cocina.json"))));
        Runtime.getRuntime().addShutdownHook(new Thread(s::close));System.out.println("LISTO "+s.uri());
    }
}
