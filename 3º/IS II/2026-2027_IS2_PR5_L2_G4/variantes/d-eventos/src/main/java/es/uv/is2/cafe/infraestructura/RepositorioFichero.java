package es.uv.is2.cafe.infraestructura;
import java.util.*;
import java.nio.file.*;
import java.io.*;
import com.google.gson.Gson;
import es.uv.is2.cafe.aplicacion.Repositorio;
import es.uv.is2.cafe.dominio.Modelo.Registro;
/** Un escritor por fichero. Sustitución atómica local; no es una base de datos distribuida. */
public final class RepositorioFichero implements Repositorio {
    private final Path fichero;
    private final Gson gson = new Gson();
    private Map<String,Registro> registros = new LinkedHashMap<>();
    public RepositorioFichero(Path fichero) {
        this.fichero = fichero.toAbsolutePath();
        try {
            if (Files.exists(this.fichero)) {
                Registro[] leidos = gson.fromJson(Files.readString(this.fichero),Registro[].class);
                if (leidos == null) throw new IOException("Almacén vacío o corrupto");
                for (Registro r : leidos) registros.put(r.pedido().id(),r);
            }
        } catch (IOException | RuntimeException e) { throw new IllegalStateException("No se pudo abrir el almacén",e); }
    }
    public synchronized void guardar(Registro r) {
        Map<String,Registro> copia = new LinkedHashMap<>(registros);
        copia.put(r.pedido().id(),r);
        Path temporal = null;
        try {
            Files.createDirectories(fichero.getParent());
            temporal = Files.createTempFile(fichero.getParent(),"pedidos-",".tmp");
            Files.writeString(temporal,gson.toJson(copia.values()));
            Files.move(temporal,fichero,StandardCopyOption.ATOMIC_MOVE,StandardCopyOption.REPLACE_EXISTING);
            registros = copia;
        } catch (IOException e) { throw new IllegalStateException("No se pudo guardar el pedido",e); }
        finally { if (temporal != null) try { Files.deleteIfExists(temporal); } catch (IOException ignored) { } }
    }
    public synchronized Optional<Registro> buscar(String id) { return Optional.ofNullable(registros.get(id)); }
    public synchronized List<Registro> todos() { return List.copyOf(registros.values()); }
}
