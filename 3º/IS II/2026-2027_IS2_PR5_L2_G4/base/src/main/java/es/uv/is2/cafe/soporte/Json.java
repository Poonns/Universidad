package es.uv.is2.cafe.soporte;
import com.google.gson.*;
import com.google.gson.stream.JsonReader;
import java.io.StringReader;
import java.util.*;
import static es.uv.is2.cafe.dominio.Modelo.*;
public final class Json {
    public static final Gson GSON = new Gson();
    private Json() { }
    public static String escribir(Object valor) { return GSON.toJson(valor); }
    public static Solicitud solicitud(String texto) {
        try {
            JsonReader lector = new JsonReader(new StringReader(texto));
            lector.setStrictness(Strictness.STRICT);
            JsonObject o = JsonParser.parseReader(lector).getAsJsonObject();
            if (lector.peek() != com.google.gson.stream.JsonToken.END_DOCUMENT) throw new IllegalArgumentException("Contenido adicional");
            String tipo = cadena(o.get("tipo"));
            List<Linea> lineas = new ArrayList<>();
            for (JsonElement elemento : o.getAsJsonArray("lineas")) {
                JsonObject l = elemento.getAsJsonObject();
                JsonPrimitive cantidad = l.getAsJsonPrimitive("cantidad");
                if (!cantidad.isNumber()) throw new IllegalArgumentException("La cantidad debe ser un entero");
                lineas.add(new Linea(cadena(l.get("codigo")),cantidad.getAsBigDecimal().intValueExact()));
            }
            boolean llevar = false;
            if (o.has("paraLlevar")) {
                JsonPrimitive p = o.getAsJsonPrimitive("paraLlevar");
                if (!p.isBoolean()) throw new IllegalArgumentException("paraLlevar debe ser booleano");
                llevar = p.getAsBoolean();
            }
            return new Solicitud(tipo,lineas,llevar);
        } catch (Exception e) { throw new IllegalArgumentException("Solicitud JSON inválida",e); }
    }
    private static String cadena(JsonElement e) {
        if (e == null || !e.isJsonPrimitive() || !e.getAsJsonPrimitive().isString())
            throw new IllegalArgumentException("Se esperaba texto");
        return e.getAsString();
    }
}
