package es.uv.is2.mascota;

public class PruebasCajaNegra {

    public static void main(String[] args) {
        
        //casos D y L
        int[][] datosJuego = {
            {50, 50, 50}, {81, 50, 50}, {50, 19, 50}, {81, 19, 50},
            {79, 50, 50}, {80, 50, 50}, {81, 50, 50}, {50, 19, 50}, {50, 20, 50}, {50, 21, 50}, {80, 20, 50}
        };
        String[] idsJuego = {"D1", "D2", "D3", "D4", "L1", "L2", "L3", "L4", "L5", "L6", "L7"};

        for (int i = 0; i < datosJuego.length; i++) {
            Mascota m = new Mascota("Luna", datosJuego[i][0], datosJuego[i][1], datosJuego[i][2]);
            System.out.println("CASO " + idsJuego[i] + " ACCION JUGAR ENTRADA " + datosJuego[i][0] + "/" + datosJuego[i][1] + "/" + datosJuego[i][2]);
            System.out.println("ANTES nombre=" + m.getNombre() + " hambre=" + m.getHambre() + " energia=" + m.getEnergia() + " felicidad=" + m.getFelicidad() + " color=" + m.getColor() + " comidas=" + m.getComidas());
            
            try {
                ServicioJuego servicio = new ServicioJuego(m);
                servicio.jugar();
                System.out.println("RESULTADO aceptada");
            } catch (IllegalArgumentException e) {
                System.out.println("RESULTADO rechazada; IllegalArgumentException: " + e.getMessage());
            }
            
            System.out.println("DESPUES nombre=" + m.getNombre() + " hambre=" + m.getHambre() + " energia=" + m.getEnergia() + " felicidad=" + m.getFelicidad() + " color=" + m.getColor() + " comidas=" + m.getComidas());
            System.out.println();
        }

        //casos N
        String[] datosNombre = {null, "", "   ", "a", "a".repeat(20), "a".repeat(21), " Nube ", " " + "a".repeat(20) + " "};
        for (int i = 0; i < datosNombre.length; i++) {
            Mascota m = new Mascota("Luna", 50, 50, 50);
            String entrada = (datosNombre[i] == null) ? "null" : "[" + datosNombre[i] + "]";
            
            System.out.println("CASO N" + (i + 1) + " ACCION RENOMBRAR ENTRADA " + entrada);
            System.out.println("ANTES nombre=" + m.getNombre() + " hambre=" + m.getHambre() + " energia=" + m.getEnergia() + " felicidad=" + m.getFelicidad() + " color=" + m.getColor() + " comidas=" + m.getComidas());
            
            try {
                ServicioAspecto servicio = new ServicioAspecto(m);
                servicio.renombrar(datosNombre[i]);
                System.out.println("RESULTADO aceptada");
            } catch (IllegalArgumentException e) {
                System.out.println("RESULTADO rechazada; IllegalArgumentException: " + e.getMessage());
            }
            
            System.out.println("DESPUES nombre=" + m.getNombre() + " hambre=" + m.getHambre() + " energia=" + m.getEnergia() + " felicidad=" + m.getFelicidad() + " color=" + m.getColor() + " comidas=" + m.getComidas());
            System.out.println();
        }

        //casos T
        Mascota mt = new Mascota("Luna", 50, 40, 50);
        String[] accionesT = {"JUGAR", "JUGAR", "JUGAR", "DESCANSAR"};
        
        for (int i = 0; i < accionesT.length; i++) {
            System.out.println("CASO T" + (i + 1) + " ACCION " + accionesT[i] + " ENTRADA Transicion");
            System.out.println("ANTES nombre=" + mt.getNombre() + " hambre=" + mt.getHambre() + " energia=" + mt.getEnergia() + " felicidad=" + mt.getFelicidad() + " color=" + mt.getColor() + " comidas=" + mt.getComidas());
            
            try {
                if (accionesT[i].equals("JUGAR")) {
                    ServicioJuego servicio = new ServicioJuego(mt);
                    servicio.jugar();
                } else {
                    ServicioDescanso servicio = new ServicioDescanso(mt);
                    servicio.descansar();
                }
                System.out.println("RESULTADO aceptada");
            } catch (IllegalArgumentException e) {
                System.out.println("RESULTADO rechazada; IllegalArgumentException: " + e.getMessage());
            }
            
            System.out.println("DESPUES nombre=" + mt.getNombre() + " hambre=" + mt.getHambre() + " energia=" + mt.getEnergia() + " felicidad=" + mt.getFelicidad() + " color=" + mt.getColor() + " comidas=" + mt.getComidas());
            System.out.println("PUEDE_JUGAR " + mt.puedeJugar());
            System.out.println();
        }
    }
}
