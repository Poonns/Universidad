package es.uv.is2.mascota;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.junit.jupiter.api.Assertions.*;

class PR3JuegoTest {

    @Test
    void jugarActualizaLosTresNiveles() {
        Mascota m = new Mascota("Luna", 50, 50, 50);
        ServicioJuego servicio = new ServicioJuego(m);
        servicio.jugar();
        assertEquals(60, m.getHambre());
        assertEquals(30, m.getEnergia());
        assertEquals(65, m.getFelicidad());
    }

    @Test
    void rechazarNoCambiaElEstado() {
        Mascota m = new Mascota("Luna", 50, 19, 50);
        ServicioJuego servicio = new ServicioJuego(m);
        assertThrows(IllegalArgumentException.class, () -> servicio.jugar());
        assertEquals(50, m.getHambre());
        assertEquals(19, m.getEnergia());
        assertEquals(50, m.getFelicidad());
    }

    @Test
    void actualizarNombre() {
        Mascota mascota = new Mascota("Mascota");
        ServicioAspecto servicioAspecto = new ServicioAspecto(mascota);
        servicioAspecto.renombrar("Nuevo nombre");
        assertEquals(mascota.getNombre(), "Nuevo nombre");
    }

    @Test
    void actualizaColores0(){
        Mascota mascota = new Mascota("Mascota");
        ServicioAspecto servicioAspecto = new ServicioAspecto(mascota);
        
        servicioAspecto.cambiarColor(ColorMascota.MIEL);
        assertEquals(mascota.getColor(), ColorMascota.MIEL);
    }

    @Test
    void actualizaColores1(){
        Mascota mascota = new Mascota("Mascota");
        ServicioAspecto servicioAspecto = new ServicioAspecto(mascota);
        
        servicioAspecto.cambiarColor(ColorMascota.CORAL);
        assertEquals(mascota.getColor(), ColorMascota.CORAL);
    }

    @Test
    void actualizaColores2(){
        Mascota mascota = new Mascota("Mascota");
        ServicioAspecto servicioAspecto = new ServicioAspecto(mascota);
        
        servicioAspecto.cambiarColor(ColorMascota.LAVANDA);
        assertEquals(mascota.getColor(), ColorMascota.LAVANDA);
    }
    
    @Test
    void rechazoConHambreInadecuada(){
        Mascota mascotaRechazo0 = new Mascota("Mascota Rechazo 0", 90, 100, 50);
        
        ServicioJuego servicioJuegoRechazo0 = new ServicioJuego(mascotaRechazo0);
        
        assertThrows(IllegalArgumentException.class, servicioJuegoRechazo0::jugar);

        assertEquals(mascotaRechazo0.getHambre(), 90);
        assertEquals(mascotaRechazo0.getEnergia(), 100);
        assertEquals(mascotaRechazo0.getFelicidad(), 50);
    }
    
    @Test
    void rechazoConEnergiaInadecuada(){
        Mascota mascotaRechazo1 = new Mascota("Mascota Rechazo 0", 20, 10, 50);
        
        ServicioJuego servicioJuegoRechazo1 = new ServicioJuego(mascotaRechazo1);
        
        assertThrows(IllegalArgumentException.class, servicioJuegoRechazo1::jugar);

        assertEquals(mascotaRechazo1.getHambre(), 20);
        assertEquals(mascotaRechazo1.getEnergia(), 10);
        assertEquals(mascotaRechazo1.getFelicidad(), 50);
    }



    @Test
    void pruebaJuegoPermitido(){
        Mascota mascota = new Mascota("Nombre", 60, 25, 50);
        ServicioJuego servicioJuego = new ServicioJuego(mascota);
        servicioJuego.jugar();
        assertEquals(70, mascota.getHambre());
        assertEquals(5, mascota.getEnergia());
        assertEquals(65, mascota.getFelicidad());
    }

    @Test
    void pruebaSaturacionPermitido(){
        Mascota mascota = new Mascota("Nombre", 60, 25, 95);
        ServicioJuego servicioJuego = new ServicioJuego(mascota);
        servicioJuego.jugar();
        assertEquals(70, mascota.getHambre());
        assertEquals(5, mascota.getEnergia());
        assertEquals(100, mascota.getFelicidad());
    }

    @ParameterizedTest
    @CsvSource({
        // Decisiones
        "50, 50, true",
        "81, 50, false",
        "50, 19, true",
        "81, 19, false",
        // Casos frontera
        "79, 50, true",
        "80, 50, true",
        "81, 50, false",
        "50, 19, false",
        "50, 20, false",
        "50, 21, true",
        "80, 20, false",
        })
    void permisoDeJuego(int hambre, int energia, boolean esperado) {
        Mascota m = new Mascota("Luna", hambre, energia, 50);
        assertEquals(esperado, m.puedeJugar());
    }


}