
--EJERCICIO CONCEPTOS---------------------------------------
%%
%class MiAnalizador
%standalone
%line
%column

%xstate COMENTARIO

num = [0-9]+
identificador = [a-zA-Z][a-zA-Z0-9]*

%{
    int nivel = 0;
    int cont_nums = 0;

    private Symbol symbol(int tipo, Object valor){
        return new Symbol(tipo, yyline, yycolumn, valor);
    }
%}

%init{
    System.out.println("Iniciando analizador...");
%init}

%eof{
    System.out.println("Total número: " + cont_nums);
%eof}

%%

<YYINITIAL> "/*" { 
    nivel++;
    yybegin(COMENTARIO);  
}
<COMENTARIO> "/*" { nivel++; }
<COMENTARIO> "*/" {
    nivel--;
    if(nivel == 0){
        yybegin(YYINITIAL);
    }
}

<COMENTARIO> [^*/]+ { }
<COMENTARIO> "*" { }
<COMENTARIO> "/" { }
<COMENTARIO> <<EOF>> {
    System.out.println("Error: comentario no cerrado");
    System.exit(1);
}

{num} { 
    cont_nums++;
    return symbol(sym.num, yytext());
    }
{identificador} { System.out.println("Identificador " + yytext()); }
{identificador} { return new Symbol(sym.id, yyline, yycolumn, yytext()); }

"=" { return new Symbol(sym.IGUAL, yyline, yycolumn); }
"+" { System.out.println("Suma"); }
";" { System.out.println("Punto y coma"); }

[ \t\r\n]+ { }

. { System.out.println("Error léxico: " + yytext()); }

--EJERCICIO 1--------------------------------------------------------
%%
%class AnalizadorExamen
%standalone
%line
%column

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE

identificador = [a-zA-Z][a-zA-Z0-9_]*
num = [0-9]+(\.[0-9]+)?

%{
    int nivel = 0;
    int cont_nums = 0;
%}

%eof{
    System.out.println("Total numeros: " + cont_nums);
%eof}

%%
<YYINITIAL> "//" {yybegin(COMENTARIO_LINEA);}
<YYINITIAL> "/*" {
    nivel++;
    yybegin(COMENTARIO_BLOQUE);
}

<COMENTARIO_LINEA> [^\r\n]+ { }
<COMENTARIO_LINEA> \r\n|\r|\n { yybegin(YYINITIAL); }

<COMENTARIO_BLOQUE> "/*" {nivel++;}
<COMENTARIO_BLOQUE> "*/" {
    nivel--;
    if(nivel == 0){
        yybegin(YYINITIAL);
    }
}
<COMENTARIO_BLOQUE> [^*/]+ { }
<COMENTARIO_BLOQUE> "*" { }
<COMENTARIO_BLOQUE> "/" { }
<COMENTARIO_BLOQUE> <<EOF>> {
    System.out.println("Error: comentario no cerrado");
    System.exit(1);
}

"int" {System.out.println("TIPO INT");}
"float" {System.out.println("TIPO FLOAT");}
"print" {System.out.println("TIPO PRINT");}

{num} {
    cont_nums++;
    System.out.println("Numero: " + yytext());
    }
{identificador} {System.out.println("Identificador: " + yytext());}

"+" {System.out.println("SUMA");}
"-" {System.out.println("RESTA");}
"*" {System.out.println("MULTIPLICACION");}
"/" {System.out.println("DIVISION");}
"=" {System.out.println("IGUAL");}
";" {System.out.println("PUNTO Y COMA");}

[ \r\t\n]+ { }

. {System.out.println("Error léxico: " + yytext() + "Linea: " (yyline +1 ) + "Columna: " (yycolumn + 1 ));}

--Ejercicio2----------------------------------------
%%
%class AnalizadorControl
%standalone
%line
%column

%xstate COMENTARIO_LINEA

identificador = [a-z][a-z0-9_]*
num = 0|[1-9][0-9]*

%%
<YYINITIAL> "//" {yybegin(COMENTARIO_LINEA);}

<COMENTARIO_LINEA> [^\n\r]+ { }
<COMENTARIO_LINEA> \r\n|\r|\n {yybegin(YYINITIAL);}
<COMENTARIO_LINEA> <<EOF>> {yybegin(YYINITIAL);}

"while" {System.out.println("WHILE");}
"if" {System.out.println("IF");}
"else" {System.out.println("ELSE");}

{identificador} {System.out.println("Identificador: " + yytext());}
{num} {System.out.println("Numero: " + yytext());}

[\t\r\n]+ { }

"=" {System.out.println("ASIGNACION");}
"==" {System.out.println("IGUALDAD");}
"!=" {System.out.println("DESIGUALDAD");}
"<" {System.out.println("MENOR QUE");}
">" {System.out.println("MAYOR QUE");}
"(" {System.out.println("APERTURA PARENTESIS");}
")" {System.out.println("CERRAR PARENTESIS");}
"{" {System.out.println("APERTURA LLAVE");}
"}" {System.out.println("CERRAR LLAVE");}

. {System.out.println("Error léxico: " + yytext() +  "Linea: "  + (yyline + 1) + "Columna: " + (yycolumn + 1));}

--Examen23/24----------------------------------------------------------
%%
%class AnalizadorCadenas
%standalone
%line
%column

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA 

%{
    int total_literales = 0;
    int espacios = 0;
    StringBuilder contenido = new StringBuilder();
%}

%eof{
    System.out.println("Hay " + total_literales + " literales en el codigo fuente");
%eof}

%%
<YYINITIAL> "//" {yybegin(COMENTARIO_LINEA);}
<YYINITIAL> "/*" {yybegin(COMENTARIO_BLOQUE);}
<YYINITIAL> \" {
    espacios = 0;
    contenido.setLength(0);
    yybegin(CADENA);
}
<YYINITIAL> [^] { }


<COMENTARIO_LINEA> [^\r\n]+ { }
<COMENTARIO_LINEA> \r\n|\r|\n {yybegin(YYINITIAL);}

<COMENTARIO_BLOQUE> "*/" {yybegin(YYINITIAL);}
<COMENTARIO_BLOQUE> [^*/]+ { }
<COMENTARIO_BLOQUE> "*" { }
<COMENTARIO_BLOQUE> "/" { }

<CADENA> \" {
    total_literales++;
    System.out.println((yyline + 1) + ": " + contenido + " (" + espacios + " espacios)");
    yybegin(YYINITIAL);
}
<CADENA> \\[^\r\n] {contenido.append(yytext());}
<CADENA> [^"\\\r\n ]+ {contenido.append(yytext());}
<CADENA> " " {
    espacios++;
    contenido.append(yytext());
} 

--Examen22/23---------------------------------------------
%%
%class AnalizadorWhile
%unicode
%line
%column
%char
%standalone 

%xstate COMENTARIO

%{
    int contador = 0;
    StringBuilder linea = new StringBuilder();
    boolean tienewhile = false;

%}

%init{

%init}

%eof{
    if(contador == 0){
        System.out.println("La palabra while no aparece en el codigo");
    }
%eof}

%%
<YYINITIAL> "//" {
    linea.append(yytext());
    yybegin(COMENTARIO);
}

<COMENTARIO> [^\n\r]+ {linea.append(yytext());}
<COMENTARIO> \r\n|\r|\n {
    yybegin(YYINITIAL);
    if(tienewhile && contador < 9){
        if (contador == 0) {
            System.out.println("Líneas que contienen la palabra clave while:");
        }
        contador++;
        System.out.println(contador + ">" + linea);
    }
    linea.setLength(0);
    tienewhile = false;
}

<YYINITIAL> "while" { 
    tienewhile = true;
    linea.append(yytext());
}
<YYINITIAL> [a-zA-Z0-9_]+ {linea.append(yytext());}
<YYINITIAL> "/" {linea.append(yytext());}
<YYINITIAL> [^a-zA-Z0-9_/\r\n]+ {linea.append(yytext());}
<YYINITIAL> \r\n|\r|\n {
    if(tienewhile && contador < 9){
        if (contador == 0) {
            System.out.println("Líneas que contienen la palabra clave while:");
        }
        contador++;
        System.out.println(contador + ">" + linea);
    }
    linea.setLength(0);
    tienewhile = false;
}

--Ejercico3--------------------------------------------
%%
%class AnalizadorAsignacion
%standalone
%line
%column
%char

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA

%{
    int contador_asignaciones = 0;
    StringBuilder linea = new StringBuilder();
    int total_asignaciones = 0;
    int num_linea = 0;
%}

%init{

%init}

%eof{
    if(total_asignaciones == 0){
        System.out.println("No se han encontrado asignaciones en el codigo");
    } else{
        System.out.println("Total de asignaciones: " + total_asignaciones);
    }
%eof}

%%
<YYINITIAL> "//" {
    linea.append(yytext());
    yybegin(COMENTARIO_LINEA);
}
<YYINITIAL> "/*" {
    linea.append(yytext());
    yybegin(COMENTARIO_BLOQUE);
}
<YYINITIAL> \" {
    linea.append(yytext());
    yybegin(CADENA);
}

<COMENTARIO_LINEA> [^\r\n]+ {linea.append(yytext());}
<COMENTARIO_LINEA> \r\n|\r|\n {
    if(contador_asignaciones > 0){
        if(num_linea == 0){
            System.out.println("Lineas que contienen asignaciones:");
        }
        num_linea++;
        total_asignaciones += contador_asignaciones;
        System.out.println(num_linea + " >" + linea + "(" + contador_asignaciones + "asignaciones)");
    }
    contador_asignaciones = 0;
    linea.setLength(0);
    yybegin(YYINITIAL);
}

<COMENTARIO_BLOQUE> [^*/\r\n]+ {linea.append(yytext());}
<COMENTARIO_BLOQUE> \r\n|\r|\n {
    if(contador_asignaciones > 0){
        if(num_linea == 0){
            System.out.println("Lineas que contienen asignaciones:");
        }
        num_linea++;
        total_asignaciones += contador_asignaciones;
        System.out.println(num_linea + " >" + linea + "(" + contador_asignaciones + "asignaciones)");
    }
    contador_asignaciones = 0;
    linea.setLength(0);
}
<COMENTARIO_BLOQUE> "/" {linea.append(yytext());}
<COMENTARIO_BLOQUE> "*" {linea.append(yytext());}
<COMENTARIO_BLOQUE> "*/" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<CADENA> "\\\"" {linea.append(yytext());}
<CADENA> [^\"\\]+ {linea.append(yytext());}
<CADENA> \\ {linea.append(yytext());}
<CADENA> \" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<YYINITIAL> "=" {
    contador_asignaciones++;
    linea.append(yytext());
}
<YYINITIAL> "=="|"!="|"<="|">=" {linea.append(yytext());}
<YYINITIAL> [a-zA-Z0-9_]+ {linea.append(yytext());}
<YYINITIAL> "/" {linea.append(yytext());}
<YYINITIAL> [^a-zA-Z0-9_/\r\n=\"]+ {linea.append(yytext());}
<YYINITIAL> \r\n|\r|\n {
    if(contador_asignaciones > 0){
        if(num_linea == 0){
            System.out.println("Lineas que contienen asignaciones:");
        }
        num_linea++;
        total_asignaciones += contador_asignaciones;
        System.out.println(num_linea + " >" + linea + "(" + contador_asignaciones + "asignaciones)");
    }
    contador_asignaciones = 0;
    linea.setLength(0);
}

--Examen21/22-----------------------------------------------
%%
%class AnalizadorLexico
%unicode
%line
%column
%char
%standalone
%xstate COMENTARIO

%{
    StringBuilder linea = new StringBuilder();
    StringBuilder comentario_actual = new StringBuilder();
    StringBuilder comentarios = new StringBuilder();
    StringBuilder errores = new StringBuilder();
    boolean error = false;
    int pos_error = 0;
    String tipo_error = "";
    String texto_error = "";

%}

%init{

%init}

%eof{
    if(errores.length() == 0){
        System.out.println("No hay errores léxicos");
        if(comentarios.length() == 0){
            System.out.println("No hay comentarios");
        } else {
            System.out.println("COMENTARIOS: \n\n" + comentarios);
        }
    } else {
        System.out.println("ERRORES LÉXICOS: \n\n" + errores);
        if(comentarios.length() == 0){
            System.out.println("No hay comentarios");
        } else {
            System.out.println("COMENTARIOS: \n\n" + comentarios);
        }
    }
%eof}

%%
<YYINITIAL> "#" {yybegin(COMENTARIO);}

<COMENTARIO> [^\r\n]+ {
    linea.append(yytext());
    comentario_actual.append(yytext());
    }
<COMENTARIO> \r\n|\r|\n {
    if(!error){
        comentarios.append(comentario_actual);
    } else {
        if(tipo_error.equals("identificador")){
            errores.append("Identificador " + texto_error + " demasiado largo en línea " + (yyline + 1) + " (el máximo son 8 carácteres): \n");
        } else {
            errores.append("Cáracter " + texto_error + " no reconocido en línea " + (yyline + 1));
        }
        errores.append(linea).append("\n");
        errores.append(" ".repeat(pos_error)).append("^\n\n");
    }
    error = false;
    comentario_actual.setLength(0);
    linea.setLength(0);
    yybegin(YYINITIAL);
}

<YYINITIAL> [a-zA-Z]+ {
    linea.append(yytext());
    if(yytext().length() > 8){
        if(!error){
            error = true;
            pos_error = yycolumn;
            tipo_error = "identificador";
            texto_error = yytext();
        }
    }
}
<YYINITIAL> [0-9]+ {linea.append(yytext());}
<YYINITIAL> "+"|"*"|";"|"/"|"<-"|"-"|" "|\t {linea.append(yytext());}
<YYINITIAL> . {
    linea.append(yytext());
    if(!error){
        error = true;
        pos_error = yycolumn;
        tipo_error = "caracter";
        texto_error = yytext();
    }
}
<YYINITIAL> \r\n|\r|\n { 
    if(!error){
        comentarios.append(comentario_actual);
    } else {
        if(tipo_error.equals("identificador")){
            errores.append("Identificador " + texto_error + " demasiado largo en línea " + (yyline + 1) + " (el máximo son 8 carácteres): \n");
        } else {
            errores.append("Cáracter " + texto_error + " no reconocido en línea " + (yyline + 1) + " :\n");
        }
        errores.append(linea).append("\n");
        errores.append(" ".repeat(pos_error)).append("^\n\n");
    }
    error = false;
    comentario_actual.setLength(0);
    linea.setLength(0);
}

--Ejercicio4------------------------------------------
%%
%class AnalizadorLexico
%standalone
%line
%column
%unicode

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA

%{
    StringBuilder linea = new StringBuilder();
    StringBuilder llamadas = new StringBuilder();
    String salida_linea = "";
    int pr = 0;
    int prln = 0;
    int total_pr = 0;
    int total_prln = 0;
    int total_llamadas = 0;
    int cont_linea = 1;
%}

%eof{
    if(total_llamadas == 0){
        System.out.println("No se han encontrado llamadas de impresion");
    } else {
        System.out.println("Lineas que contienen llamadas de impresion: \n\n" + llamadas + "\n\n Total de llamadas:" + total_llamadas + "\n print: " + total_pr + "\n println: " + total_prln);
    }
%eof}

%%
<YYINITIAL> "//" {
    linea.append(yytext());
    yybegin(COMENTARIO_LINEA);
}
<YYINITIAL> "/*" {
    linea.append(yytext());
    yybegin(COMENTARIO_BLOQUE);
}
<YYINITIAL> \" {
    linea.append(yytext());
    yybegin(CADENA);
}

<COMENTARIO_LINEA> [^\r\n/]+ {linea.append(yytext());}
<COMENTARIO_LINEA> "/" {linea.append(yytext());}
<COMENTARIO_LINEA> \r\n|\r|\n {
    if(pr + prln > 0){
        if(pr + prln == 1){
            salida_linea = cont_linea + " >" + linea + " (" + (pr + prln) + " llamada)";
            llamadas.append(salida_linea).append("\n");
            cont_linea++;
        } else {
            salida_linea = cont_linea + " >" + linea + " (" + (pr + prln) + " llamadas)";
            llamadas.append(salida_linea).append("\n");
            cont_linea++;
        }
    }
    linea.setLength(0);
    total_pr += pr;
    total_prln += prln;
    pr = 0;
    prln = 0;
    yybegin(YYINITIAL);

}

<COMENTARIO_BLOQUE> [^*/\r\n]+ {linea.append(yytext());}
<COMENTARIO_BLOQUE> "/" {linea.append(yytext());}
<COMENTARIO_BLOQUE> "*" {linea.append(yytext());}
<COMENTARIO_BLOQUE> \r\n|\r|\n {
    if(pr + prln > 0){
        if(pr + prln == 1){
            salida_linea = cont_linea + " >" + linea + " (" + (pr + prln) + " llamada)";
            llamadas.append(salida_linea).append("\n");
            cont_linea++;
        } else {
            salida_linea = cont_linea + " >" + linea + " (" + (pr + prln) + " llamadas)";
            llamadas.append(salida_linea).append("\n");
            cont_linea++;
        }
    }
    linea.setLength(0);
    total_pr += pr;
    total_prln += prln;
    pr = 0;
    prln = 0;
}
<COMENTARIO_BLOQUE> "*/" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<CADENA> [^\"\\\r\n]+ {linea.append(yytext());}
<CADENA> \\[^\r\n] {linea.append(yytext());}
<CADENA> \" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<YYINITIAL> "System"[ \t]*"."[ \t]*"out"[ \t]*"."[ \t]*"print"[ \t]*"(" {
    pr++;
    total_llamadas++;
    linea.append(yytext());
}
<YYINITIAL> "System"[ \t]*"."[ \t]*"out"[ \t]*"."[ \t]*"println"[ \t]*"(" {
    prln++;
    total_llamadas++;
    linea.append(yytext());
}
<YYINITIAL> [a-zA-Z0-9_]+ | "/" {linea.append(yytext());}
<YYINITIAL> [^a-zA-Z0-9_\r\n\"/]+ {linea.append(yytext());}
<YYINITIAL> \r\n|\r|\n {
    if(pr + prln > 0){
        if(pr + prln == 1){
            salida_linea = cont_linea + " >" + linea + " (" + (pr + prln) + " llamada)";
            llamadas.append(salida_linea).append("\n");
            cont_linea++;
        } else {
            salida_linea = cont_linea + " >" + linea + " (" + (pr + prln) + " llamadas)";
            llamadas.append(salida_linea).append("\n");
            cont_linea++;
        }
    }
    linea.setLength(0);
    total_pr += pr;
    total_prln += prln;
    pr = 0;
    prln = 0;
}

--Ejercicio5----------------------------------------
%%
%class AnalizadorLexico
%standalone
%line
%column

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA

enteros = 0|[1-9][0-9]*
decimales = 0\.[0-9]+ | [1-9][0-9]*\.[0-9]+
identificador = "_"[a-zA-Z0-9_]* | [a-zA-Z][a-zA-Z0-9_]*

%{
    StringBuilder salida = new StringBuilder();
    int ent = 0;
    int dec = 0;

%}

%eof{
    if(salida.length() == 0){
        System.out.println("No se han encontrado literales numericos");
    } else {
        System.out.println("LITERALES NUMERICOS: \n");
        System.out.println(salida + "\n");
        System.out.println("RESUMEN: \n");
        System.out.println("Enteros: " + ent + "\n Decimales: " + dec + "\n Total literales: " + (ent + dec));
    }
%eof}

%%
<YYINITIAL> "//" {yybegin(COMENTARIO_LINEA);}
<YYINITIAL> "/*" {yybegin(COMENTARIO_BLOQUE);}
<YYINITIAL> \" {yybegin(CADENA);}

<COMENTARIO_LINEA> [^\r\n]+ { }
<COMENTARIO_LINEA> \r\n|\r|\n {yybegin(YYINITIAL);}

<COMENTARIO_BLOQUE> [^/*\r\n]+ { }
<COMENTARIO_BLOQUE> "/" { }
<COMENTARIO_BLOQUE> "*" { }
<COMENTARIO_BLOQUE> \r\n|\r|\n {    }
<COMENTARIO_BLOQUE> "*/" {yybegin(YYINITIAL);}

<CADENA> [^\"\\\r\n]+ { }
<CADENA> \\[^\r\n] { }
<CADENA> \" {yybegin(YYINITIAL);}

<YYINITIAL> {identificador} { }
<YYINITIAL> "/"|"*" { }
<YYINITIAL> [^a-zA-Z0-9_/*\"\r\n]+ { }
<YYINITIAL> {enteros} {
    ent++;
    salida.append("Linea " + (yyline + 1) + ", columna: " + (yycolumn + 1) + ": " + yytext() + "(entero)").append("\n");
}
<YYINITIAL> {decimales} {
    dec++;
    salida.append("Linea " + (yyline + 1) + ", columna: " + (yycolumn + 1) + ": " + yytext() + "(decimal)").append("\n");
}

<YYINITIAL> \r\n|\r|\n { }

--Ejercicio6-------------------------------------
%%
%class AnalizadorLexico
%standalone
%line
%column
%unicode

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA

identificador_min = [a-z][a-zA-Z0-9_]*
identificador_may = [A-Z][a-zA-Z0-9_]*

%{
    StringBuilder errores = new StringBuilder();
    StringBuilder linea = new StringBuilder();
    StringBuilder identificadores_validos = new StringBuilder();
    boolean hayerror = false;
    int pos_column = 0;
    int pos_linea = 0;
    String id_error = "";

%}

%eof{
    if(errores.length() == 0){
        System.out.println("No hay errores lexicos")
    } else {
        System.out.println("ERRORES LEXICOS: \n\n" + errores);
    }
    
    if(identificadores_validos.length() == 0){
        System.out.println("No se han encontrado identificadores validos con mayuscula inicial");
    } else {
        System.out.println("IDENTIFICADORES VALIDOS CON MAYUSCULA INICIAL: \n\n" + identificadores_validos);
    }
%eof}

%%
<YYINITIAL> "//" {
    linea.append(yytext());
    yybegin(COMENTARIO_LINEA);
}
<YYINITIAL> "/*" {
    linea.append(yytext());
    yybegin(COMENTARIO_BLOQUE);
}
<YYINITIAL> \" {
    linea.append(yytext());
    yybegin(CADENA);
}

<COMENTARIO_LINEA> [^\r\n] {linea.append(yytext());}
<COMENTARIO_LINEA> \r\n|\r|\n {
    if(hayerror){
        errores.append("Identificador " + id_error + " demasiado largo en linea " + pos_linea + ": \n");
        errores.append(linea + "\n");
        errores.append (" ".repeat(pos_column - 1)).append("^\n\n");
        hayerror = false;
    }
    linea.setLength(0);
    yybegin(YYINITIAL);
}

<COMENTARIO_BLOQUE> [^\r\n/*]+ {linea.append(yytext());}
<COMENTARIO_BLOQUE> "/" | "*" {linea.append(yytext());}
<COMENTARIO_BLOQUE> \r\n|\r|\n {
    if(hayerror){
        errores.append("Identificador " + id_error + " demasiado largo en linea " + pos_linea + ": \n");
        errores.append(linea + "\n");
        errores.append (" ".repeat(pos_column - 1)).append("^\n\n");
        hayerror = false;
    }
    linea.setLength(0);
}
<COMENTARIO_BLOQUE> "*/" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<CADENA> [^"\\\r\n]+ {linea.append(yytext());}
<CADENA> \\[^\r\n] {linea.append(yytext());}
<CADENA> \" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<YYINITIAL> {identificador_min} { 
    linea.append(yytext());
    if(yytext().length() > 10){
        if(!hayerror){
            hayerror = true;
            pos_column = (yycolumn + 1);
            pos_linea = (yyline + 1);
            id_error = yytext();
        }
    }
}
<YYINITIAL> {identificador_may} {
    linea.append(yytext());
    if(yytext().length() > 10){
        if(!hayerror){
            hayerror = true;
            pos_column = (yycolumn + 1);
            pos_linea = (yyline + 1);
            id_error = yytext();
        }
    } else {
        identificadores_validos.append("Linea " + (yyline + 1) + ", columna " + (yycolumn + 1) + ": " + yytext() + "\n");
    }
}

<YYINITIAL> [0-9]+ {linea.append(yytext());}
<YYINITIAL> [^a-zA-Z0-9"/*\r\n]+ {linea.append(yytext());}
<YYINITIAL> "/" {linea.append(yytext());}
<YYINITIAL> \r\n|\r|\n {
    if(hayerror){
        errores.append("Identificador " + id_error + " demasiado largo en linea " + pos_linea + ": \n");
        errores.append(linea + "\n");
        errores.append (" ".repeat(pos_column - 1)).append("^\n\n");
        hayerror = false;
    }
    linea.setLength(0);
}


--Examen23-----------------------------------
%%
%class AnalizadorCadenas
%unicode
%standalone
%line
%column
%char

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA

%{
    StringBuilder cont_cadena = new StringBuilder();
    StringBuilder salida = new StringBuilder();
    int espacios = 0;
    int total_literales = 0;
%}

%eof{
    if(salida.length() == 0){
        System.out.println("No se han encontrado literales");
    } else{
        System.out.println(salida + "Hay " + total_literales + " en el codigo fuente");
    }
%eof}

%%
<YYINITIAL> "//" {yybegin(COMENTARIO_LINEA);}
<YYINITIAL> "/*" {yybegin(COMENTARIO_BLOQUE);}
<YYINITIAL> \" {yybegin(CADENA);}

<COMENTARIO_LINEA> [^\r\n]+ { }
<COMENTARIO_LINEA> \r\n|\r|\n {yybegin(YYINITIAL);}

<COMENTARIO_BLOQUE> [^/*\r\n]+ { }
<COMENTARIO_BLOQUE> "/" | "*" { }
<COMENTARIO_BLOQUE> \r\n|\r|\n { }
<COMENTARIO_BLOQUE> "*/" {yybegin(YYINITIAL);}

<CADENA> [^"\\\r\n ]+ {cont_cadena.append(yytext());}
<CADENA> " " {
    espacios++;
    cont_cadena.append(yytext());
}
<CADENA> \\[^\r\n] {cont_cadena.append(yytext());}
<CADENA> \" {
    if(espacios > 1 || espacios == 0){ 
        salida.append((yyline + 1) + ": " + cont_cadena + "(" + espacios + "espacios ) \n");
    } else {
        salida.append((yyline + 1) + ": " + cont_cadena + "(" + espacios + "espacio ) \n");
    }
    total_literales++;
    espacios = 0;
    cont_cadena.setLength(0);
    yybegin(YYINITIAL);
}

<YYINITIAL> [a-zA-Z0-9_] { }
<YYINITIAL> [^a-zA-Z0-9_/*\n\r] { }
<YYINITIAL> "/" | "*" { }
<YYINITIAL> \r\n|\r|\n { }

--Ejercicio7----------------------------------------------

%%
%class AnalizadorLexico
%unicode
%standalone
%line
%column

%xstate COMENTARIO_LINEA
%xstate COMENTARIO_BLOQUE
%xstate CADENA

identificador = [a-zA-Z_][a-zA-Z0-9_]*

%{
    StringBuilder linea = new StringBuilder();
    StringBuilder salida = new StringBuilder();
    int declaraciones = 0;
    int cont_int = 0;
    int cont_double = 0;
    int cont_string = 0;
    boolean haydeclaracion = false;
    int cont_linea = 1;
%}

%eof{
    if (salida.length() == 0) {
        System.out.println("No se han encontrado declaraciones de variables");
    } else {
        System.out.println("LINEAS CON DECLARACIONES:\n");
        System.out.println(salida);
        System.out.println("RESUMEN:");
        System.out.println("int: " + cont_int);
        System.out.println("double: " + cont_double);
        System.out.println("String: " + cont_string);
        System.out.println("Total de declaraciones: "
                + (cont_int + cont_double + cont_string));
    }
%eof}

%%
<YYINITIAL> "//" {
    linea.append(yytext());
    yybegin(COMENTARIO_LINEA);
}

<YYINITIAL> "/*" {
    linea.append(yytext());
    yybegin(COMENTARIO_BLOQUE);
}

<YYINITIAL> \" {
    linea.append(yytext());
    yybegin(CADENA);
}

<COMENTARIO_LINEA> [^\r\n]+ {linea.append(yytext());}

<COMENTARIO_LINEA> \r\n|\r|\n {
    if (haydeclaracion) {
        salida.append(cont_linea + " >" + linea + "\n");
        salida.append("   Declaraciones: " + declaraciones + "\n\n");
        cont_linea++;
    }
    haydeclaracion = false;
    declaraciones = 0;
    linea.setLength(0);
    yybegin(YYINITIAL);
}

<COMENTARIO_BLOQUE> [^/*\r\n]+ {linea.append(yytext());}
<COMENTARIO_BLOQUE> "/"|"*" {linea.append(yytext());}
<COMENTARIO_BLOQUE> "*/" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}
<COMENTARIO_BLOQUE> \r\n|\r|\n {
    if (haydeclaracion) {
        salida.append(cont_linea + " >" + linea + "\n");
        salida.append("   Declaraciones: " + declaraciones + "\n\n");
        cont_linea++;
    }

    haydeclaracion = false;
    declaraciones = 0;
    linea.setLength(0);
}

<CADENA> [^\"\\\r\n]+ {linea.append(yytext());}
<CADENA> \\[^\r\n] {linea.append(yytext());}
<CADENA> \" {
    linea.append(yytext());
    yybegin(YYINITIAL);
}

<YYINITIAL> "int"[ \t]+{identificador} {
    linea.append(yytext());
    cont_int++;
    haydeclaracion = true;
    declaraciones++;
}
<YYINITIAL> "double"[ \t]+{identificador} {
    linea.append(yytext());
    cont_double++;
    haydeclaracion = true;
    declaraciones++;
}
<YYINITIAL> "String"[ \t]+{identificador} {
    linea.append(yytext());
    cont_string++;
    haydeclaracion = true;
    declaraciones++;
}
<YYINITIAL> {identificador} {linea.append(yytext());}
<YYINITIAL> [0-9]+ {linea.append(yytext());}
<YYINITIAL> "/"|"*" {linea.append(yytext());}
<YYINITIAL> [^a-zA-Z0-9_/*\"\r\n]+ {linea.append(yytext());}
<YYINITIAL> \r\n|\r|\n {
    if (haydeclaracion) {
        salida.append(cont_linea + " >" + linea + "\n");
        salida.append("   Declaraciones: " + declaraciones + "\n\n");
        cont_linea++;
    }
    haydeclaracion = false;
    declaraciones = 0;
    linea.setLength(0);
}

--Examen21-------------------------------
%%
%class AnalizadorLexico
%unicode
%standalone
%line
%column

%xstate COMENTARIO_LINEA

%{
    StringBuilder linea = new StringBuilder();
    StringBuilder salida = new StringBuilder();
    StringBuilder comentario = new StringBuilder();
    StringBuilder salida_comentario = new StringBuilder();
    int pos_error = 0;
    boolean hayerror = false;
%}

%eof{
    if(salida.length() == 0){
        System.out.println("No hay errores lexicos");
    } else {
        System.out.println("ERRORES LEXICOS: \n\n" + salida + "\n\n");
    }
    if(salida_comentario.length() == 0){
        System.out.println("No hay comentarios");
    } else {
        System.out.println("COMENTARIOS: \n\n" + salida_comentario);
    }
%eof}

identificador = [a-zA-Z]+

%%
<YYINITIAL> "#" {
    linea.append(yytext());
    comentario.append(yytext());
    yybegin(COMENTARIO_LINEA);
}

<COMENTARIO_LINEA> [^\r\n]+ {
    linea.append(yytext());
    comentario.append(yytext());
}
<COMENTARIO_LINEA> \r\n|\r|\n {
    if(hayerror){
        salida.append(linea);
        salida.append(" ".repeat(pos_error - 1)).append("^\n\n");
    } else {
        salida_comentario.append(comentario + "\n");
    }
    hayerror = false;
    linea.setLength(0);
    comentario.setLength(0);
    yybegin(YYINITIAL);
}

<YYINITIAL> {identificador} {
    if (yytext().length() > 8){
        if(!hayerror){
            hayerror = true;
            pos_error = yycolumn + 1;
            salida.append("Identificador " + yytext() + " demasiado largo en linea " + (yyline + 1) + " (el maximo son 8 caracteres) : \n");
        }
    }
    linea.append(yytext());
}
<YYINITIAL> [0-9]+ {linea.append(yytext());}
<YYINITIAL> "+"|"-"|"/"|"<-"|";"|"*"|" "|\t {linea.append(yytext());}
<YYINITIAL> . {
    if(!hayerror){
        hayerror = true;
        pos_error = yycolumn + 1;
        salida.append("Caracter " + yytext() + " no reconocido en linea " + (yyline + 1) + ": \n");
    }
    linea.append(yytext());
}
<YYINITIAL> \r\n|\r|\n {
    if(hayerror){
        salida.append(linea + "\n");
        salida.append(" ".repeat(pos_error - 1)).append("^\n\n");
    }
    hayerror = false;
    linea.setLength(0);
}