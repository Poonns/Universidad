# Autor: Juan Roselló García
## Funcionalidad actualizada: F5 - 
## Fecha: 2026-10-20

PS C:\Users\Usuario\OneDrive\Escritorio\prueba-java\2026-2027_IS2_L2_G4> git diff --cached
diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
index e69de29..7303ad9 100644
--- a/docs/notas-ensayo.md
+++ b/docs/notas-ensayo.md
@@ -0,0 +1,3 @@
+# Autor: Juan Roselló García
+## Funcionalidad actualizada: F5 - 
+## Fecha: 2026-10-20
\ No newline at end of file
diff --git a/src/main/java/es/uv/is2/mascota/Ser
vicioHistorial.java b/src/main/java/es/uv/is2/ma
scota/ServicioHistorial.java
index 41ecb2b..4e968c3 100644
--- a/src/main/java/es/uv/is2/mascota/ServicioHi
storial.java
+++ b/src/main/java/es/uv/is2/mascota/ServicioHi
storial.java
@@ -5,11 +5,40 @@ import java.util.Objects;
 
 public class ServicioHistorial {
     private final RegistroAcciones registro;
-    public ServicioHistorial(RegistroAcciones r
egistro) { this.registro = Objects.requireNonNul
l(registro); }
+    public ServicioHistorial(RegistroAcciones r
egistro) 
+    { 
+        this.registro = Objects.requireNonNull(
registro); 
+    }
     /** F5: null significa todas; si no, solo l
a acción indicada. Orden de registro. Lista inmu
table. */
-    public List<Evento> listar(Accion filtro) {
 throw new FuncionalidadPendienteException("F5: 
listar historial"); }
+    public List<Evento> listar(Accion filtro) 
+    { 
+        return registro.eventos().stream()
+                .filter(evento -> filtro == nul
l || evento.accion() == filtro)
+                .toList();
+    }
     /** F5: contar todos los eventos; RENOMBRAR
 y CAMBIAR_COLOR cuentan como cambios de aspecto
. */
-    public ResumenHistorial resumen() { throw n
ew FuncionalidadPendienteException("F5: resumen"
); }
+    public ResumenHistorial resumen() 
+    { 
+        int comidas = 0;
+        int juegos = 0;
+        int descansos = 0;
+        int cambiosAspecto = 0;
+
+        for (Evento evento : registro.eventos()
) {
+            switch (evento.accion()) {
+                case ALIMENTAR -> comidas++;
+                case JUGAR -> juegos++;
+                case DESCANSAR -> descansos++;
+                case RENOMBRAR, CAMBIAR_COLOR -
> cambiosAspecto++;
+            }
+        }
+
+        int total = comidas + juegos + descanso
s + cambiosAspecto;
+        return new ResumenHistorial(total, comi
das, juegos, descansos, cambiosAspecto);
+    }
     /** F5: vaciar registro sin modificar masco
ta ni reiniciar numeración. No registra un event
o. */
-    public void vaciar() { throw new Funcionali
dadPendienteException("F5: vaciar historial"); }
+    public void vaciar() 
+    { 
+        registro.vaciar();
+    }
 }
diff --git a/src/test/java/es/uv/is2/mascota/Ser
vicioHistorialTest.java b/src/test/java/es/uv/is
2/mascota/ServicioHistorialTest.java
new file mode 100644
index 0000000..84a1a1b
--- /dev/null
+++ b/src/test/java/es/uv/is2/mascota/ServicioHi
storialTest.java
@@ -0,0 +1,46 @@
+package es.uv.is2.mascota;
+
+import static org.junit.jupiter.api.Assertions.
*;
+import org.junit.jupiter.api.Test;
+
+class ServicioHistorialTest {
+    @Test void listarFiltraEnOrdenYDevuelveList
aInmutable() {
+        Mascota mascota = new Mascota("Luna");
+        RegistroAcciones registro = new Registr
oAcciones();
+        ServicioHistorial historial = new Servi
cioHistorial(registro);
+        registro.registrar(Accion.JUGAR, mascot
a);
+        registro.registrar(Accion.ALIMENTAR, ma
scota);
+        registro.registrar(Accion.JUGAR, mascot
a);
+
+        var todos = historial.listar(null);
+        assertEquals(
+                java.util.List.of(Accion.JUGAR,
 Accion.ALIMENTAR, Accion.JUGAR),
+                todos.stream().map(Evento::acci
on).toList());
+        assertEquals(java.util.List.of(1, 3),
+                historial.listar(Accion.JUGAR).
stream().map(Evento::numero).toList());
+        assertThrows(UnsupportedOperationExcept
ion.class, todos::clear);
+    }
+
+    @Test void resumenCuentaTodoElRegistroYVaci
arConservaMascotaYNumeracion() {
+        Mascota mascota = new Mascota("Luna");
+        RegistroAcciones registro = new Registr
oAcciones();
+        ServicioHistorial historial = new Servi
cioHistorial(registro);
+        registro.registrar(Accion.ALIMENTAR, ma
scota);
+        registro.registrar(Accion.JUGAR, mascot
a);
+        registro.registrar(Accion.DESCANSAR, ma
scota);
+        registro.registrar(Accion.RENOMBRAR, ma
scota);
+        registro.registrar(Accion.CAMBIAR_COLOR
, mascota);
+
+        assertEquals(new ResumenHistorial(5, 1,
 1, 1, 2), historial.resumen());
+        assertEquals(1, historial.listar(Accion
.ALIMENTAR).size());
+        assertEquals(new ResumenHistorial(5, 1,
 1, 1, 2), historial.resumen());
+
+        historial.vaciar();
+
+        assertTrue(historial.listar(null).isEmp
ty());
+        assertEquals(new ResumenHistorial(0, 0,
 0, 0, 0), historial.resumen());
+        assertEquals("Luna", mascota.getNombre(
));
+        registro.registrar(Accion.JUGAR, mascot
a);
+        assertEquals(6, historial.listar(null).
get(0).numero());
+    }
+}
(END)
PS C:\Users\Usuario\OneDrive\Escritorio\prueba-java\2026-2027_IS2_L2_G4> git status
On branch main
Your branch is up to date with 'origin/main'.

Changes to be committed:
  (use "git restore --staged <file>..." to unstage)
        modified:   src/main/java/es/uv/is2/mascota/ServicioHistorial.java
        new file:   src/test/java/es/uv/is2/mascota/ServicioHistorialTest.java

Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
        modified:   docs/notas-ensayo.md

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        target/

PS C:\Users\Usuario\OneDrive\Escritorio\prueba-java\2026-2027_IS2_L2_G4> git diff -- docs/notas-ensayo.md
diff --git a/docs/notas-ensayo.md b/docs/notas-ensayo.md
index e69de29..6da2876 100644
--- a/docs/notas-ensayo.md
+++ b/docs/notas-ensayo.md
@@ -0,0 +1,170 @@
+# Autor: Juan Roselló García
+## Funcionalidad actualizada: F5 - 
+## Fecha: 2026-10-20
+
+PS C:\Users\Usuario\OneDrive\Escritorio\prueba-
java\2026-2027_IS2_L2_G4> git diff --cached
+diff --git a/docs/notas-ensayo.md b/docs/notas-
ensayo.md
+index e69de29..7303ad9 100644
+--- a/docs/notas-ensayo.md
++++ b/docs/notas-ensayo.md
+@@ -0,0 +1,3 @@
++# Autor: Juan Roselló García
++## Funcionalidad actualizada: F5 - 
++## Fecha: 2026-10-20
+\ No newline at end of file
+diff --git a/src/main/java/es/uv/is2/mascota/Se
r
+vicioHistorial.java b/src/main/java/es/uv/is2/m
a
+scota/ServicioHistorial.java
+index 41ecb2b..4e968c3 100644
+--- a/src/main/java/es/uv/is2/mascota/ServicioH
i
+storial.java
++++ b/src/main/java/es/uv/is2/mascota/ServicioH
i
+storial.java
+@@ -5,11 +5,40 @@ import java.util.Objects;
+ 
+ public class ServicioHistorial {
+     private final RegistroAcciones registro;
+-    public ServicioHistorial(RegistroAcciones 
r
+egistro) { this.registro = Objects.requireNonNu
l
+l(registro); }
++    public ServicioHistorial(RegistroAcciones 
r
+egistro) 
++    { 
++        this.registro = Objects.requireNonNull
(
+registro); 
++    }
+     /** F5: null significa todas; si no, solo 
l
+a acción indicada. Orden de registro. Lista inm
u
+table. */
+-    public List<Evento> listar(Accion filtro) 
{
+ throw new FuncionalidadPendienteException("F5:
 
+listar historial"); }
++    public List<Evento> listar(Accion filtro) 
++    { 
++        return registro.eventos().stream()
++                .filter(evento -> filtro == nu
l
+l || evento.accion() == filtro)
++                .toList();
++    }
+     /** F5: contar todos los eventos; RENOMBRA
R
+ y CAMBIAR_COLOR cuentan como cambios de aspect
o
+. */
+-    public ResumenHistorial resumen() { throw 
n
+ew FuncionalidadPendienteException("F5: resumen
"
+); }
++    public ResumenHistorial resumen() 
++    { 
++        int comidas = 0;
++        int juegos = 0;
++        int descansos = 0;
++        int cambiosAspecto = 0;
++
++        for (Evento evento : registro.eventos(
)
+) {
++            switch (evento.accion()) {
++                case ALIMENTAR -> comidas++;
++                case JUGAR -> juegos++;
++                case DESCANSAR -> descansos++;
++                case RENOMBRAR, CAMBIAR_COLOR 
-
+> cambiosAspecto++;
++            }
++        }
++
++        int total = comidas + juegos + descans
o
+s + cambiosAspecto;
++        return new ResumenHistorial(total, com
i
+das, juegos, descansos, cambiosAspecto);
++    }
+     /** F5: vaciar registro sin modificar masc
o
+ta ni reiniciar numeración. No registra un even
t
+o. */
+-    public void vaciar() { throw new Funcional
i
+dadPendienteException("F5: vaciar historial"); 
}
++    public void vaciar() 
++    { 
++        registro.vaciar();
++    }
+ }
+diff --git a/src/test/java/es/uv/is2/mascota/Se
r
+vicioHistorialTest.java b/src/test/java/es/uv/i
s
+2/mascota/ServicioHistorialTest.java
+new file mode 100644
+index 0000000..84a1a1b
+--- /dev/null
++++ b/src/test/java/es/uv/is2/mascota/ServicioH
i
+storialTest.java
+@@ -0,0 +1,46 @@
++package es.uv.is2.mascota;
++
++import static org.junit.jupiter.api.Assertions
.
+*;
++import org.junit.jupiter.api.Test;
++
++class ServicioHistorialTest {
++    @Test void listarFiltraEnOrdenYDevuelveLis
t
+aInmutable() {
++        Mascota mascota = new Mascota("Luna");
++        RegistroAcciones registro = new Regist
r
+oAcciones();
++        ServicioHistorial historial = new Serv
i
+cioHistorial(registro);
++        registro.registrar(Accion.JUGAR, masco
t
+a);
++        registro.registrar(Accion.ALIMENTAR, m
a
+scota);
++        registro.registrar(Accion.JUGAR, masco
t
+a);
++
++        var todos = historial.listar(null);
++        assertEquals(
++                java.util.List.of(Accion.JUGAR
,
+ Accion.ALIMENTAR, Accion.JUGAR),
++                todos.stream().map(Evento::acc
i
+on).toList());
++        assertEquals(java.util.List.of(1, 3),
++                historial.listar(Accion.JUGAR)
.
+stream().map(Evento::numero).toList());
++        assertThrows(UnsupportedOperationExcep
t
+ion.class, todos::clear);
++    }
++
++    @Test void resumenCuentaTodoElRegistroYVac
i
+arConservaMascotaYNumeracion() {
++        Mascota mascota = new Mascota("Luna");
++        RegistroAcciones registro = new Regist
r
+oAcciones();
++        ServicioHistorial historial = new Serv
i
+cioHistorial(registro);
++        registro.registrar(Accion.ALIMENTAR, m
a
+scota);
++        registro.registrar(Accion.JUGAR, masco
t
+a);
++        registro.registrar(Accion.DESCANSAR, m
a
+scota);
++        registro.registrar(Accion.RENOMBRAR, m
a
+scota);
++        registro.registrar(Accion.CAMBIAR_COLO
R
+, mascota);
++
++        assertEquals(new ResumenHistorial(5, 1
,
+ 1, 1, 2), historial.resumen());
++        assertEquals(1, historial.listar(Accio
n
+.ALIMENTAR).size());
++        assertEquals(new ResumenHistorial(5, 1
,
+ 1, 1, 2), historial.resumen());
++
++        historial.vaciar();
++
++        assertTrue(historial.listar(null).isEm
p
+ty());
++        assertEquals(new ResumenHistorial(0, 0
,
+ 0, 0, 0), historial.resumen());
++        assertEquals("Luna", mascota.getNombre
(
+));
++        registro.registrar(Accion.JUGAR, masco
t
+a);
++        assertEquals(6, historial.listar(null)
.
+get(0).numero());
++    }
++}
+(END)
(END)