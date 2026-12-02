package es.uv.is2.cafe.soporte;
import java.util.*;
import es.uv.is2.cafe.aplicacion.Cafeteria;
/** Una orden por línea; se pueden mantener varias consolas abiertas. */
public final class Consola {
    private Consola() { }
    public static void ejecutar(Cafeteria cafe) {
        System.out.println("Orden: JSON de solicitud | ver ID | comandas | enviar ID | salir");
        Scanner in = new Scanner(System.in);
        while (in.hasNextLine()) {
            String linea = in.nextLine().trim();
            if (linea.equals("salir")) return;
            if (linea.isBlank()) continue;
            try {
                if (linea.startsWith("enviar ") && cafe instanceof es.uv.is2.cafe.transporte.ClientePedidos c) {
                    System.out.println(Json.escribir(c.enviar(linea.substring(7).trim()))); continue;
                }
                Object r = linea.startsWith("ver ") ? cafe.consultar(linea.substring(4).trim()) :
                    linea.equals("comandas") ? cafe.comandas() : cafe.registrar(Json.solicitud(linea));
                System.out.println(Json.escribir(r));
            } catch (RuntimeException e) { System.out.println(Json.escribir(Map.of("error",e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage()))); }
        }
    }
}
