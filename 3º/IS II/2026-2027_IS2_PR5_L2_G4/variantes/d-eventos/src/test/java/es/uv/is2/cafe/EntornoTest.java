package es.uv.is2.cafe;
    import org.junit.jupiter.api.Test;
    import com.google.gson.Gson;
    import static org.junit.jupiter.api.Assertions.*;
    class EntornoTest {
        @Test void javaYJsonDisponibles() {
            assertTrue(Runtime.version().feature() >= 21);
            assertEquals("{\"listo\":true}", new Gson().toJson(java.util.Map.of("listo",true)));
        }
    }
