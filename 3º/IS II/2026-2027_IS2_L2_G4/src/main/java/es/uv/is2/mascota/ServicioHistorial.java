package es.uv.is2.mascota;

import java.util.List;
import java.util.Objects;

public class ServicioHistorial {
    private final RegistroAcciones registro;
    public ServicioHistorial(RegistroAcciones registro) 
    { 
        this.registro = Objects.requireNonNull(registro); 
    }
    /** F5: null significa todas; si no, solo la acción indicada. Orden de registro. Lista inmutable. */
    public List<Evento> listar(Accion filtro) 
    { 
        return registro.eventos().stream()
                .filter(evento -> filtro == null || evento.accion() == filtro)
                .toList();
    }
    /** F5: contar todos los eventos; RENOMBRAR y CAMBIAR_COLOR cuentan como cambios de aspecto. */
    public ResumenHistorial resumen() 
    { 
        int comidas = 0;
        int juegos = 0;
        int descansos = 0;
        int cambiosAspecto = 0;

        for (Evento evento : registro.eventos()) {
            switch (evento.accion()) {
                case ALIMENTAR -> comidas++;
                case JUGAR -> juegos++;
                case DESCANSAR -> descansos++;
                case RENOMBRAR, CAMBIAR_COLOR -> cambiosAspecto++;
            }
        }

        int total = comidas + juegos + descansos + cambiosAspecto;
        return new ResumenHistorial(total, comidas, juegos, descansos, cambiosAspecto);
    }
    /** F5: vaciar registro sin modificar mascota ni reiniciar numeración. No registra un evento. */
    public void vaciar() 
    { 
        registro.vaciar();
    }
}
