Autor: Daniel Benito Marimon
Funcionalidad Actualizada: F3 - Descanso
Fecha: 2026-10-20

PS C:\Users\Daniel\Documents\2. PROYECTOS UNIVERSIDAD\IS 2\Practicas\2026-2027_IS2_L2_G4> git status
On branch feature/f3-descansar
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
        modified:   docs/notas-ensayo.md
        modified:   src/main/java/es/uv/is2/mascota/ServicioDescanso.java

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        target/

PS C:\Users\Daniel\Documents\2. PROYECTOS UNIVERSIDAD\IS 2\Practicas\2026-2027_IS2_L2_G4> git diff --cached
diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
index e69de29..db66221 100644
--- a/docs/notas-ensayo.md
+++ b/docs/notas-ensayo.md
@@ -0,0 +1,3 @@
+Autor: Daniel Benito Marimon
+Funcionalidad Actualizada: F3 - Descanso
+Fecha: 2026-10-20
\ No newline at end of file
diff --git a/src/main/java/es/uv/is2/mascota/ServicioDescanso.java b/src/main/java/es/uv/is2/mascota/
ServicioDescanso.java
index e429727..ffa0955 100644
--- a/src/main/java/es/uv/is2/mascota/ServicioDescanso.java
+++ b/src/main/java/es/uv/is2/mascota/ServicioDescanso.java
@@ -7,5 +7,11 @@ public class ServicioDescanso {
     public ServicioDescanso(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
     /** F3: rechazar energia == 100; energia +30, hambre +5. Felicidad no cambia.
      * Rechazo: IllegalArgumentException; validar todo antes de modificar el modelo. */
-    public void descansar() { throw new FuncionalidadPendienteException("F3: descansar"); }
+    public void descansar() { 
+        if (mascota.getEnergia() == 100) 
+            throw new IllegalArgumentException("No se puede descansar con energia al maximo");
+        else 
+            this.mascota.ajustarEstado(5, 30, 0);
+    }
 }
+

# Revisor: Christian Gombáu Gómez
## Funciona?: OK
## Fecha: 2026-10-20 