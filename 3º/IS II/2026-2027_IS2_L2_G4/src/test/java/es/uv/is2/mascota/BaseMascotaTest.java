package es.uv.is2.mascota;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Test;

class BaseMascotaTest {
    @Test void estadoInicialConocido() {
        Mascota m = new Mascota(" Luna ");
        assertEquals("Luna", m.getNombre()); assertEquals(50, m.getHambre());
        assertEquals(50, m.getEnergia()); assertEquals(50, m.getFelicidad());
        assertEquals(0, m.getComidas()); assertEquals(ColorMascota.MIEL, m.getColor());
    }
    @Test void constructorRechazaDatosInvalidos() {
        assertThrows(IllegalArgumentException.class, () -> new Mascota(" "));
        assertThrows(IllegalArgumentException.class, () -> new Mascota(null));
        assertThrows(IllegalArgumentException.class, () -> new Mascota("a".repeat(21)));
        assertThrows(IllegalArgumentException.class, () -> new Mascota("Luna", -1, 50, 50));
        assertThrows(IllegalArgumentException.class, () -> new Mascota("Luna", 50, 101, 50));
        assertThrows(IllegalArgumentException.class, () -> new Mascota("Luna", 50, 50, -1));
    }
    @Test void limitaNivelesSinDesbordar() {
        Mascota m = new Mascota("Luna", 10, 95, 90);
        m.ajustarEstado(-20, 30, Integer.MAX_VALUE);
        assertEquals(0, m.getHambre()); assertEquals(100, m.getEnergia()); assertEquals(100, m.getFelicidad());
        m.ajustarEstado(Integer.MAX_VALUE, Integer.MIN_VALUE, Integer.MIN_VALUE);
        assertEquals(100, m.getHambre()); assertEquals(0, m.getEnergia()); assertEquals(0, m.getFelicidad());
    }
    @Test void cadaMascotaTieneSuEstado() {
        Mascota a = new Mascota("A"), b = new Mascota("B");
        a.ajustarEstado(-10, 0, 0); assertEquals(50, b.getHambre());
    }
    @Test void eventoGuardaFotografiaYListaInmutable() {
        Mascota m = new Mascota("Luna"); RegistroAcciones r = new RegistroAcciones();
        r.registrar(Accion.ALIMENTAR, m); var copia = r.eventos();
        m.ajustarEstado(10, 0, 0); r.registrar(Accion.JUGAR, m);
        assertEquals(50, copia.get(0).hambre()); assertEquals(1, copia.size());
        assertEquals(60, r.eventos().get(1).hambre());
        assertThrows(UnsupportedOperationException.class, () -> copia.clear());
    }
    @Test void vaciarConservaNumeracionYEstado() {
        Mascota m = new Mascota("Luna"); RegistroAcciones r = new RegistroAcciones();
        r.registrar(Accion.JUGAR, m); r.vaciar(); assertTrue(r.eventos().isEmpty());
        r.registrar(Accion.DESCANSAR, m); assertEquals(2, r.eventos().get(0).numero());
        assertEquals(50, m.getEnergia());
    }
    @Test void controladorRegistraUnaVezTrasLaOperacion() {
        Mascota m = new Mascota("Luna"); RegistroAcciones r = new RegistroAcciones();
        new ControladorMascota(m, r).ejecutar(Accion.JUGAR, () -> m.ajustarEstado(10, -20, 15));
        assertEquals(1, r.eventos().size()); assertEquals(30, r.eventos().get(0).energia());
    }
    @Test void controladorNoRegistraRechazosNiPendientes() {
        Mascota m = new Mascota("Luna"); RegistroAcciones r = new RegistroAcciones();
        var c = new ControladorMascota(m, r);
        assertThrows(IllegalArgumentException.class, () -> c.ejecutar(Accion.JUGAR, () -> { throw new IllegalArgumentException("Ensayo"); }));
        assertThrows(FuncionalidadPendienteException.class, () -> c.ejecutar(Accion.JUGAR, () -> { throw new FuncionalidadPendienteException("Ensayo"); }));
        assertTrue(r.eventos().isEmpty()); assertEquals(50, m.getEnergia());
    }
}
