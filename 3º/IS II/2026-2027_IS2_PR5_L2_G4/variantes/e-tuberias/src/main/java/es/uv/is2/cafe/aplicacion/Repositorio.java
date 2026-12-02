package es.uv.is2.cafe.aplicacion;
import java.util.*;
import es.uv.is2.cafe.dominio.Modelo.Registro;
public interface Repositorio {
    void guardar(Registro registro);
    Optional<Registro> buscar(String id);
    List<Registro> todos();
}
