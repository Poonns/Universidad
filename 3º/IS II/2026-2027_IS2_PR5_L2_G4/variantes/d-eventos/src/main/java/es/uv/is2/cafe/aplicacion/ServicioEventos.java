package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.dominio.Reglas;
import es.uv.is2.cafe.eventos.*;
import static es.uv.is2.cafe.dominio.Modelo.*;
/** El emisor solo conoce el contrato de publicación; no conoce los receptores. */
public final class ServicioEventos {
    private final Repositorio repositorio;
    private final Publicador publicador;
    public ServicioEventos(Repositorio r,Publicador p) { repositorio=r;publicador=p; }
    public Resultado registrar(Solicitud s) {
        // TODO D1: guardar el pedido, publicar y comunicar fallos sin deshacer la confirmación.
        throw new UnsupportedOperationException("PENDIENTE D1");
    }
    public Resultado consultar(String id) {
        Registro r=repositorio.buscar(id).orElseThrow(() -> new NoSuchElementException("Pedido no encontrado"));
        // Consultar el pedido no reconstruye ni repite los efectos de los consumidores.
        return new Resultado(r.pedido(),"CONSULTAR_REGISTRO_DE_FALLOS",List.of());
    }
}
