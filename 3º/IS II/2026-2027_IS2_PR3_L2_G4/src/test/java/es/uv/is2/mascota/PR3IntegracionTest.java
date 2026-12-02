package es.uv.is2.mascota;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.junit.jupiter.api.Assertions.*;

public class PR3IntegracionTest {

    @Test
    public void accionValida() {
        Mascota mascota = new Mascota("Luna", 50, 50, 50);

        RegistroAcciones registro = new RegistroAcciones();
        ControladorMascota controladorMascota = new ControladorMascota(mascota, registro);
        ServicioJuego servicioJuego = new ServicioJuego(mascota);

        controladorMascota.ejecutar(Accion.JUGAR, servicioJuego::jugar);

        assertEquals(mascota.getHambre(), 60);
        assertEquals(mascota.getEnergia(), 30);
        assertEquals(mascota.getFelicidad(), 65);

        assertEquals(mascota.getNombre(), "Luna");
        assertEquals(mascota.getColor(), ColorMascota.MIEL);
        assertEquals(mascota.getComidas(), 0);

        assertEquals(registro.eventos().size(), 1);
        if(registro.eventos().size() == 1){
            assertEquals(registro.eventos().get(0).accion(), Accion.JUGAR);
            assertEquals(registro.eventos().get(0).hambre(), 60);
            assertEquals(registro.eventos().get(0).energia(), 30);
            assertEquals(registro.eventos().get(0).felicidad(), 65);
        }

    }
    
    @Test
    public void rechazo() {
        Mascota mascota = new Mascota("Luna", 50, 19, 50);
        RegistroAcciones registro = new RegistroAcciones();
        ControladorMascota controladorMascota = new ControladorMascota(mascota, registro);
        ServicioJuego servicioJuego = new ServicioJuego(mascota);

        assertThrows(IllegalArgumentException.class, 
            ()->controladorMascota.ejecutar(Accion.JUGAR, servicioJuego::jugar));
        
        assertEquals(mascota.getHambre(), 50);
        assertEquals(mascota.getEnergia(), 19);
        assertEquals(mascota.getFelicidad(), 50);

        assertEquals(mascota.getNombre(), "Luna");
        assertEquals(mascota.getColor(), ColorMascota.MIEL);
        assertEquals(mascota.getComidas(), 0);

        assertEquals(registro.eventos().isEmpty(), true);
    }
}
