package es.uv.is2.cafe.aplicacion;
import java.util.List;
import static es.uv.is2.cafe.dominio.Modelo.*;
public interface Cafeteria {
    Resultado registrar(Solicitud solicitud);
    Resultado consultar(String id);
    List<Comanda> comandas();
}
