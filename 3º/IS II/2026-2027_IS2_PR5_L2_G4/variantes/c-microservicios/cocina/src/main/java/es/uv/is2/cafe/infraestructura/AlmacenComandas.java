package es.uv.is2.cafe.infraestructura;
import java.util.*;
import java.nio.file.*;
import java.io.*;
import com.google.gson.Gson;
import es.uv.is2.cafe.dominio.Comanda;
public final class AlmacenComandas {
    private final Path fichero;
    private Map<String,Comanda> datos=new LinkedHashMap<>();
    public AlmacenComandas(Path fichero) {
        this.fichero=fichero.toAbsolutePath();
        try {
            if (Files.exists(this.fichero)) {
                Comanda[] leidos=new Gson().fromJson(Files.readString(this.fichero),Comanda[].class);
                if (leidos==null) throw new IOException("Almacén corrupto");
                for (Comanda c:leidos) datos.put(c.idPedido(),c);
            }
        } catch (IOException | RuntimeException e) { throw new IllegalStateException("No se pudo abrir cocina",e); }
    }
    public synchronized Optional<Comanda> buscar(String id) { return Optional.ofNullable(datos.get(id)); }
    public synchronized List<Comanda> todas() { return List.copyOf(datos.values()); }
    public synchronized void guardar(Comanda c) {
        Map<String,Comanda> copia=new LinkedHashMap<>(datos);copia.put(c.idPedido(),c);
        Path temporal=null;
        try {
            Files.createDirectories(fichero.getParent());
            temporal=Files.createTempFile(fichero.getParent(),"cocina-",".tmp");
            Files.writeString(temporal,new Gson().toJson(copia.values()));
            Files.move(temporal,fichero,StandardCopyOption.ATOMIC_MOVE,StandardCopyOption.REPLACE_EXISTING);
            datos=copia;
        } catch (IOException e) { throw new IllegalStateException("No se pudo guardar comanda",e); }
        finally { if (temporal!=null) try { Files.deleteIfExists(temporal); } catch (IOException ignored) { } }
    }
}
