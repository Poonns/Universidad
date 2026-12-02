import java_cup.runtime.*;

%%

%class LexicalAnalyzerMIPS
%unicode
%cup
%line
%column

%{
    private int profundidad = 0;

    private Symbol symbol(int type) {
        return new Symbol(type, yyline, yycolumn);
    }

    private Symbol symbol(int type, Object value) {
        return new Symbol(type, yyline, yycolumn, value);
    }
%}

LETRA   = [a-zA-Z]
DIGITO  = [0-9]
ID      = {LETRA}{1,8}
NUMERO  = {DIGITO}+
ESPACIO = [ \t\r\n]

%state COMENTARIO

%%

<YYINITIAL> {
    "leer"          { return symbol(sym.LEER); }
    "mostrar"       { return symbol(sym.MOSTRAR); }
    {ID}            { return symbol(sym.ID, yytext()); }
    {NUMERO}        { return symbol(sym.NUM, Integer.valueOf(yytext())); }
    ";"             { return symbol(sym.PYC); }
    "<-"            { return symbol(sym.ASIGNA); }
    "+"             { return symbol(sym.SUMA); }
    "-"             { return symbol(sym.RESTA); }
    "*"             { return symbol(sym.MULT); }
    "/"             { return symbol(sym.DIVI); }
    "^"             { return symbol(sym.POT); }
    "("             { return symbol(sym.PARABRE); }
    ")"             { return symbol(sym.PARCIERRA); }
    "//".*          { /* comentario de linea: se ignora */ }
    "/*"            { profundidad = 1; yybegin(COMENTARIO); }
    {ESPACIO}       { /* se ignora */ }
    <<EOF>>         { return symbol(sym.EOF); }
}

<COMENTARIO> {
    "/*"  { profundidad++; }
    "*/"  { profundidad--; if (profundidad == 0) yybegin(YYINITIAL); }
    [^]   { /* cualquier otro caracter dentro del comentario: se ignora */ }
}
