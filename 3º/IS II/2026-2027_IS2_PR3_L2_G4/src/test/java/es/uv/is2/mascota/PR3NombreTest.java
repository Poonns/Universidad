package es.uv.is2.mascota;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.junit.jupiter.api.Assertions.*;

public class PR3NombreTest {
    
    @Test
    public void nombreRechazado() {
        Mascota mascota = new Mascota(" Nombre válido valid ");
        new ServicioAspecto(mascota).renombrar(" Nombre válido valid ");
        assertEquals(mascota.getNombre(), "Nombre válido valid");
    }

}
