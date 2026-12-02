# Autor: Héctor Pons Castellano
## Funcionalidad actualizada: F1 - ALIMENTAR
### Fecha: 2026-09-20

git status
On branch feature/f1-alimentar
Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
        modified:   docs/notas-ensayo.md
        modified:   src/main/java/es/uv/is2/mascota/Mascota.java
        modified:   src/main/java/es/uv/is2/mascota/ServicioAlimentacion.java

git diff --cached
Untracked files:
  (use "git add <file>..." to include in what will be committed)
        target/


     /** F1 y F2 deben editar ESTA MISMA línea desde la base inicial.
      * F1 añade hambre <= 80. F2 añade energia >= 20. La integración conservará ambas. */
     public boolean puedeJugar() {
-        return true;
+        return this.hambre <= 80;
     }
 }
diff --git a/src/main/java/es/uv/is2/mascota/ServicioAlimentacion.java b/src/main/java/es/uv/
is2/mascota/ServicioAlimentacion.java
index 77e6263..d44f9af 100644
--- a/src/main/java/es/uv/is2/mascota/ServicioAlimentacion.java
+++ b/src/main/java/es/uv/is2/mascota/ServicioAlimentacion.java
@@ -7,5 +7,11 @@ public class ServicioAlimentacion {
     public ServicioAlimentacion(Mascota mascota) { this.mascota = Objects.requireNonNull(mas
cota); }
     /** F1: rechazar hambre == 0; hambre -20, energia +5; incrementar comidas una vez. Felic
idad no cambia.
      * Rechazo: IllegalArgumentException; validar todo antes de modificar el modelo. */
-    public void alimentar() { throw new FuncionalidadPendienteException("F1: alimentar"); }
-}
+    public void alimentar() { 
+        if (mascota.getHambre() == 0) {
+            throw new IllegalArgumentException("La mascota no tiene hambre.");
+        }
+        mascota.ajustarEstado(-20, 5, 0);
+        mascota.incrementarComidas();
+    }
+}
\ No newline at end of file

# Revisor: juan Roselló García
## Funciona?: OK 
## Fecha: 2026-10-20