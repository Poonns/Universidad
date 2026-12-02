package es.uv.is2.mutacion;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import static org.junit.jupiter.api.Assertions.*;

class ReglaJuegoTest {
    @ParameterizedTest
    @CsvSource({"50, 50, true ","81, 19, false","50,20,true","81,50,false","50,19,false"

    })
    void respetaElPermiso(int hambre, int energia, boolean esperado) {
        assertEquals(esperado, new ReglaJuego().permite(hambre, energia));

    }
}
