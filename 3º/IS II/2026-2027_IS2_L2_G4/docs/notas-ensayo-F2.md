# Autor: Christian Gombáu Gómez.
## Funcionalidad Actualizada: F2 - Jugar
## Fecha: 2026-10-20

PS D:\IngenieriaDelSoftwareISI\ISI2\2026-2027_IS2_L2_G4> git status
On branch feature/f2-jugar
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
        modified:   docs/notas-ensayo.md
        modified:   src/main/java/es/uv/is2/mascota/Mascota.java
        modified:   src/main/java/es/uv/is2/mascota/ServicioJuego.java

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        target/

PS D:\IngenieriaDelSoftwareISI\ISI2\2026-2027_IS2_L2_G4> git diff --cached
diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
index e69de29..c9d0585 100644
--- a/docs/notas-ensayo.md
+++ b/docs/notas-ensayo.md
@@ -0,0 +1,3 @@
+# Autor: Christian Gombáu Gómez.
+## Funcionalidad Actualizada: F2 - Jugar
+## Fecha: 2026-10-20
\ No newline at end of file
diff --git a/src/main/java/es/uv/is2/mascota/Mascota.java b/src/main/java/es/uv/is2/mascota/Mascota.java
index 12501e8..9a07ddc 100644
--- a/src/main/java/es/uv/is2/mascota/Mascota.java
+++ b/src/main/java/es/uv/is2/mascota/Mascota.java
@@ -42,6 +42,6 @@ public class Mascota {
     /** F1 y F2 deben editar ESTA MISMA línea desde la base inicial.
      * F1 añade hambre <= 80. F2 añade energia >= 20. La integración conservará ambas. */
     public boolean puedeJugar() {
-        return true;
+        return this.energia >= 20;
     }
 }
diff --git a/src/main/java/es/uv/is2/mascota/ServicioJuego.java b/src/main/java/es/uv/is2/mascota/ServicioJuego.java
index 4c1eddd..c7bdb06 100644
--- a/src/main/java/es/uv/is2/mascota/ServicioJuego.java
+++ b/src/main/java/es/uv/is2/mascota/ServicioJuego.java
@@ -7,5 +7,9 @@ public class ServicioJuego {
     public ServicioJuego(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
     /** F2: consultar puedeJugar(); si no, rechazar sin cambios. Hambre +10, energia -20, felicidad +15.
      * Rechazo: IllegalArgumentException; validar todo antes de modificar el modelo. */
-    public void jugar() { throw new FuncionalidadPendienteException("F2: jugar"); }
+    public void jugar() { 
+        if(!this.mascota.puedeJugar())
+            throw new IllegalArgumentException("La mascota no puede jugar.");
+        this.mascota.ajustarEstado(10, -20, 15);
+    }
 }

 # Revisor: Héctor Pons Castellano
 ## Funciona?: OK
 ## Fecha: 2026-09-20