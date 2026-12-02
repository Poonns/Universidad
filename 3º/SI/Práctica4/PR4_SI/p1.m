# Practica 4 SI - Problema 1: Propina
# Autores: Daniel Benito Marimon, NOMBRE APELLIDOS (companero/a)
#
# PLANTILLA: todo lo marcado con TODO lo tienes que rellenar tu.
# Mientras quede algun TODO, Octave dara el error "'TODO' undefined" y
# te dira la linea exacta, asi sabes lo que te falta.

clear all;
close all;

# Variables globales que usa la toolbox internamente. NO TOCAR.
global gf;
global ivn;
global ovn;
global rtab;
global deb;

deb=0;   # 1 = mensajes de depuracion

# ---------------------------------------------------------------
# 1. CREAR EL CONTROLADOR
# ---------------------------------------------------------------
CreateFis('Propina');

# ---------------------------------------------------------------
# 2. VARIABLES Y RANGOS
# ---------------------------------------------------------------
# Las entradas se puntuan de 0 a 10 (lo dice el enunciado).
# La propina es un porcentaje: piensa que rango tiene sentido
# (el enunciado dice que casi nunca pasa del 25 %).
comida_range     = [0 10];
amabilidad_range = [0 10];
rapidez_range    = [0 10];
propina_range    = [5 15];

# OJO: el orden de las entradas aqui es el orden en el que
# luego hay que pasarlas a Eval([comida amabilidad rapidez]).
DefineVariables(
                {
                 'Comida','inp',comida_range(1),comida_range(2)
                 'Amabilidad','inp',amabilidad_range(1),amabilidad_range(2)
                 'Rapidez','inp',rapidez_range(1),rapidez_range(2)
                 'Propina','out',propina_range(1),propina_range(2)
                }
);

# ---------------------------------------------------------------
# 3. CONJUNTOS DIFUSOS (funciones de pertenencia)
# ---------------------------------------------------------------
# TrapezoidalMF(conjunto, variable, x1, x2, x3, x4)
#   x1 = empieza a subir, x2 = llega a 1, x3 = empieza a bajar, x4 = llega a 0
#   Trapecio recto izquierdo: x1 = x2 = inicio del rango
#   Trapecio recto derecho:   x3 = x4 = final del rango
#   Triangulo:                x2 = x3
# Recuerda: los conjuntos vecinos deben SOLAPARSE y cubrir todo el rango.

# Comida: mala / buena
TrapezoidalMF('Mala','Comida',0.0,0.0,2.0,3.5);
TrapezoidalMF('Buena','Comida',2.0,4.0,10.0,10.0);

# Amabilidad: desagradable / agradable
TrapezoidalMF('Desagradable','Amabilidad',0.0,0.0,6.0,7.5);
TrapezoidalMF('Agradable','Amabilidad',6.0,8.0,10.0,10.0);

# Rapidez: lento / rapido
TrapezoidalMF('Lento','Rapidez',0.0,0.0,4.0,6.0);
TrapezoidalMF('Rapido','Rapidez',6.0,7.5,10.0,10.0);

# Propina: "en torno al 5 %", "en torno al 10 %", "en torno al 15 %"
# (pista: "en torno a X" suele ser un triangulo centrado en X)
TrapezoidalMF('5%','Propina',5.0,5.0,5.0,6.0);   # corregido: antes 10,10,5,6 (x1<=x2<=x3<=x4)
TrapezoidalMF('10%','Propina',5.0,6.0,7.0,8.0);
TrapezoidalMF('15%','Propina',7.0,8.0,15.0,15.0);  # corregido: antes 7,8,10,10 (la toolbox da error si x3=x4 no es el final del rango)

# Graficas de pertenencia (van al informe)
PlotMembershipFunctions('Comida','comidaMF.png');
PlotMembershipFunctions('Amabilidad','amabilidadMF.png');
PlotMembershipFunctions('Rapidez','rapidezMF.png');
PlotMembershipFunctions('Propina','propinaMF.png');

# ---------------------------------------------------------------
# 4. REGLAS
# ---------------------------------------------------------------
# Hay 2 x 2 x 2 = 8 combinaciones posibles -> 8 reglas.
# Las premisas ya estan puestas; tu decides la conclusion
# (cambia 'TODO_SET' por '5%', '10%' o '15%').
# Recuerda: la comida debe influir MENOS que el servicio.
# Puedes cambiar el peso (1.0) si quieres que alguna regla cuente menos.

# Plantilla de una regla, por si quieres anadir mas:
# NewRule('Rx','AND',1.0,
#         {
#          'Comida','is','...'
#          'Amabilidad','is','...'
#          'Rapidez','is','...'
#         },
#         {
#          'Propina','is','...'
#         }
# );

NewRule('R1','AND',1.0,
        {
         'Comida','is','Mala'
         'Amabilidad','is','Desagradable'
         'Rapidez','is','Lento'
        },
        {
         'Propina','is','5%'
        }
);

NewRule('R2','AND',1.0,
        {
         'Comida','is','Mala'
         'Amabilidad','is','Desagradable'
         'Rapidez','is','Rapido'
        },
        {
         'Propina','is','5%'
        }
);

NewRule('R3','AND',1.0,
        {
         'Comida','is','Mala'
         'Amabilidad','is','Agradable'
         'Rapidez','is','Lento'
        },
        {
         'Propina','is','5%'
        }
);

NewRule('R4','AND',1.0,
        {
         'Comida','is','Mala'
         'Amabilidad','is','Agradable'
         'Rapidez','is','Rapido'
        },
        {
         'Propina','is','10%'
        }
);

NewRule('R5','AND',1.0,
        {
         'Comida','is','Buena'
         'Amabilidad','is','Desagradable'
         'Rapidez','is','Lento'
        },
        {
         'Propina','is','5%'
        }
);

NewRule('R6','AND',1.0,
        {
         'Comida','is','Buena'
         'Amabilidad','is','Desagradable'
         'Rapidez','is','Rapido'
        },
        {
         'Propina','is','10%'
        }
);

NewRule('R7','AND',1.0,
        {
         'Comida','is','Buena'
         'Amabilidad','is','Agradable'
         'Rapidez','is','Lento'
        },
        {
         'Propina','is','10%'
        }
);

NewRule('R8','AND',1.0,
        {
         'Comida','is','Buena'
         'Amabilidad','is','Agradable'
         'Rapidez','is','Rapido'
        },
        {
         'Propina','is','15%'
        }
);

# Meter las reglas en el controlador. NO OLVIDAR.
ActivateAllRules;

# ---------------------------------------------------------------
# 5. PRUEBAS
# ---------------------------------------------------------------
# Cada fila es un caso: [comida amabilidad rapidez]
pruebas = [
           # Extremos: todo fatal y todo perfecto
            0   0   0
           10  10  10
           # Valores medios en todo
            5   5   5
           # Solo cambia la COMIDA (servicio malo): deberia variar POCO
            0   2   2
           10   2   2
           # Solo cambia la COMIDA (servicio bueno): deberia variar POCO
            0   9   9
           10   9   9
           # Solo cambia el SERVICIO (comida media): deberia variar MAS
            5   0   0
            5  10  10
           # Servicio mixto: amable pero lento / desagradable pero rapido
            7   9   1
            7   1   9
           # Casos "realistas" intermedios
            8   7   6
            3   6   8
            6   4   3
           # Barrido de amabilidad (resto fijo) para ver la "finura"
            5   2   5
            5   4   5
            5   6   5
            5   8   5
          ];

res = Eval(pruebas);

printf("\n Comida  Amabilidad  Rapidez  ->  Propina\n");
for i=1:size(pruebas,1)
  printf("  %4.1f      %4.1f      %4.1f   ->  %5.2f %%\n", ...
         pruebas(i,1), pruebas(i,2), pruebas(i,3), res(i,1));
end;

# Analisis detallado de UN caso (para explicarlo en el informe):
# que reglas se activan, con que grado, y las graficas de salida.
caso = [7 9 1];
[out ruleinp ruleout fuzzout] = EvalComplete(caso);
ShowRuleInp(ruleinp);
printf("Propina para [%g %g %g]: %f %%\n", caso(1), caso(2), caso(3), out(1));
PlotOutputs('Propina',ruleout,fuzzout,'propinaOut.png','propinaAggr.png');