package es.uv.is2.cafe;
import es.uv.is2.cafe.soporte.*;
public final class Main {
    public static void main(String[] args) {
        var app=new Composicion(args.length>0 && args[0].equals("--fallar-comandas"));
        Consola.ejecutar(app);
        System.out.println(Json.escribir(java.util.Map.of("pedidosEstadisticas",app.estadisticas.pedidos(),"totalEstadisticas",app.estadisticas.total(),"avisos",app.avisos.mensajes(),"fallos",app.bus.fallos())));
    }
}
