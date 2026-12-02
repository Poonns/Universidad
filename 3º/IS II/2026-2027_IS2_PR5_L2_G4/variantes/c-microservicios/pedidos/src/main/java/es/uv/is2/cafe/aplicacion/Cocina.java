package es.uv.is2.cafe.aplicacion;
import java.util.List;
import es.uv.is2.cafe.dominio.Modelo.Comanda;
public interface Cocina { void entregar(Comanda c); List<Comanda> listar(); }
