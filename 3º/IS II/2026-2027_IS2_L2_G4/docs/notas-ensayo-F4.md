# Autor: Alejandro Martinez
## Funcionalidad actualizada: CambiarColor y CambiarNombre
## Fecha: 2026-10-20

PS C:\Users\alejs\Desktop\is2\2026-2027_IS2_L2_G4> git diff --cached
diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
index e69de29..53e2819 100644
--- a/docs/notas-ensayo.md
+++ b/docs/notas-ensayo.md
@@ -0,0 +1,3 @@
+# Autor: Alejandro Martinez
+## Funcionalidad actualizada: CambiarColor y CambiarNombre
+## Fecha: 2026-10-20
\ No newline at end of file
diff --git a/src/main/java/es/uv/is2/mascota/Mascota.java b/src/main/java/es/uv/is2/mascota/Mascota.java
index 12501e8..74416cb 100644
--- a/src/main/java/es/uv/is2/mascota/Mascota.java
+++ b/src/main/java/es/uv/is2/mascota/Mascota.java
@@ -6,6 +6,7 @@ public class Mascota {
     private int hambre;
     private int energia;
     private int felicidad;
+    private ColorMascota color = ColorMascota.MIEL;
 
     public Mascota(String nombre) { this(nombre, 50, 50, 50); }
     /** Constructor para probar casos límite sin depender de otras funcionalidades. */
@@ -33,12 +34,19 @@ public class Mascota {
 
     /** F1: añadir contador de comidas y su actualización. Este cero es solo la base inicial. */
     public int getComidas() { return 0; }
-    /** F4: añadir campo color, inicialmente MIEL; devolver aquí su valor real. */
-    public ColorMascota getColor() { return ColorMascota.MIEL; }
-    /** F4: validar antes de cambiar el nombre; mantener las reglas del constructor. */
-    public void cambiarNombre(String nombre) { throw new FuncionalidadPendienteException("F4: nombre"); }
-    /** F4: rechazar null antes de modificar el color. */
-    public void cambiarColor(ColorMascota color) { throw new FuncionalidadPendienteException("F4: color"); }
+    /** F4: color actual de la mascota (inicialmente MIEL). */
+    public ColorMascota getColor() { return color; }
+    /** F4: valida con las mismas reglas del constructor antes de cambiar el nombre. */
+    public void cambiarNombre(String nombre) {
+        if (nombre == null || nombre.isBlank() || nombre.strip().length() > 20)
+            throw new IllegalArgumentException("El nombre debe tener entre 1 y 20 caracteres.");
+        this.nombre = nombre.strip();
+    }
+    /** F4: rechaza null antes de modificar el color. */
+    public void cambiarColor(ColorMascota color) {
+        if (color == null) throw new IllegalArgumentException("El color no puede ser nulo.");
+        this.color = color;
+    }
     /** F1 y F2 deben editar ESTA MISMA línea desde la base inicial.
      * F1 añade hambre <= 80. F2 añade energia >= 20. La integración conservará ambas. */
     public boolean puedeJugar() {
diff --git a/src/main/java/es/uv/is2/mascota/ServicioAspecto.java b/src/main/java/es/uv/is2/mascota/ServicioAspecto.java
index d5d2eab..56343dc 100644
--- a/src/main/java/es/uv/is2/mascota/ServicioAspecto.java
+++ b/src/main/java/es/uv/is2/mascota/ServicioAspecto.java
@@ -6,7 +6,7 @@ public class ServicioAspecto {
     private final Mascota mascota;
     public ServicioAspecto(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
     /** F4: delegar en Mascota.cambiarNombre. No cambiar estadísticas ni contador. */
-    public void renombrar(String nombre) { throw new FuncionalidadPendienteException("F4: renombrar"); }
+    public void renombrar(String nombre) { mascota.cambiarNombre(nombre); }
     /** F4: delegar en Mascota.cambiarColor. No cambiar estadísticas ni contador. */
-    public void cambiarColor(ColorMascota color) { throw new FuncionalidadPendienteException("F4: cambiar color"); }
+    public void cambiarColor(ColorMascota color) { mascota.cambiarColor(color); }
 }
(END)



diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
index e69de29..54b3c57 100644
--- a/docs/notas-ensayo.md
+++ b/docs/notas-ensayo.md
@@ -0,0 +1,67 @@
+# Autor: Alejandro Martinez
+## Funcionalidad actualizada: CambiarColor y CambiarNombre
+## Fecha: 2026-10-20
+
+PS C:\Users\alejs\Desktop\is2\2026-2027_IS2_L2_G4> git diff --cached
+diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
+index e69de29..53e2819 100644
+--- a/docs/notas-ensayo.md
++++ b/docs/notas-ensayo.md
+@@ -0,0 +1,3 @@
++# Autor: Alejandro Martinez
++## Funcionalidad actualizada: CambiarColor y CambiarNombre
++## Fecha: 2026-10-20
+\ No newline at end of file
+diff --git a/src/main/java/es/uv/is2/mascota/Mascota.java b/src/main/java/es/uv/is2/mascota/Mascota.java
+index 12501e8..74416cb 100644
+--- a/src/main/java/es/uv/is2/mascota/Mascota.java
++++ b/src/main/java/es/uv/is2/mascota/Mascota.java
+@@ -6,6 +6,7 @@ public class Mascota {
+     private int hambre;
+     private int energia;
+     private int felicidad;
++    private ColorMascota color = ColorMascota.MIEL;
+ 
+     public Mascota(String nombre) { this(nombre, 50, 50, 50); }
+     /** Constructor para probar casos límite sin depender de otras funcionalidades. */
+@@ -33,12 +34,19 @@ public class Mascota {
+ 
+     /** F1: añadir contador de comidas y su actualización. Este cero es solo la base inicial. */
+     public int getComidas() { return 0; }
+-    /** F4: añadir campo color, inicialmente MIEL; devolver aquí su valor real. */
+-    public ColorMascota getColor() { return ColorMascota.MIEL; }
+-    /** F4: validar antes de cambiar el nombre; mantener las reglas del constructor. */
+-    public void cambiarNombre(String nombre) { throw new FuncionalidadPendienteException("F4: nombre"); }
+-    /** F4: rechazar null antes de modificar el color. */
+-    public void cambiarColor(ColorMascota color) { throw new FuncionalidadPendienteException("F4: color"); }
++    /** F4: color actual de la mascota (inicialmente MIEL). */
++    public ColorMascota getColor() { return color; }
++    /** F4: valida con las mismas reglas del constructor antes de cambiar el nombre. */
++    public void cambiarNombre(String nombre) {
++        if (nombre == null || nombre.isBlank() || nombre.strip().length() > 20)
++            throw new IllegalArgumentException("El nombre debe tener entre 1 y 20 caracteres.");
++        this.nombre = nombre.strip();
++    }
++    /** F4: rechaza null antes de modificar el color. */
++    public void cambiarColor(ColorMascota color) {
++        if (color == null) throw new IllegalArgumentException("El color no puede ser nulo.");
++        this.color = color;
++    }
+     /** F1 y F2 deben editar ESTA MISMA línea desde la base inicial.
+      * F1 añade hambre <= 80. F2 añade energia >= 20. La integración conservará ambas. */
+     public boolean puedeJugar() {
+diff --git a/src/main/java/es/uv/is2/mascota/ServicioAspecto.java b/src/main/java/es/uv/is2/mascota/ServicioAspecto.java
+index d5d2eab..56343dc 100644
+--- a/src/main/java/es/uv/is2/mascota/ServicioAspecto.java
++++ b/src/main/java/es/uv/is2/mascota/ServicioAspecto.java
+@@ -6,7 +6,7 @@ public class ServicioAspecto {
+     private final Mascota mascota;
+     public ServicioAspecto(Mascota mascota) { this.mascota = Objects.requireNonNull(mascota); }
+     /** F4: delegar en Mascota.cambiarNombre. No cambiar estadísticas ni contador. */
+-    public void renombrar(String nombre) { throw new FuncionalidadPendienteException("F4: renombrar"); }
++    public void renombrar(String nombre) { mascota.cambiarNombre(nombre); }
+     /** F4: delegar en Mascota.cambiarColor. No cambiar estadísticas ni contador. */
+-    public void cambiarColor(ColorMascota color) { throw new FuncionalidadPendienteException("F4: cambiar color"); }
++    public void cambiarColor(ColorMascota color) { mascota.cambiarColor(color); }
+ }
+(END)
\ No newline at end of file
PS C:\Users\alejs\Desktop\is2\2026-2027_IS2_L2_G4> 

# Revisor: Daniel Benito Marimon
## Funciona?: OK 
## Fecha: 2026-10-20
