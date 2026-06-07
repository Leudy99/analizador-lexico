%{
#include <stdio.h>
#include <string.h>

int linea = 1;
int columna = 1;

void emitir(const char *tipo) {
    printf("%s\t%s\t%d\t%d\n", tipo, yytext, linea, columna);
    columna += yyleng;
}

void error_lexico(const char *mensaje) {
    printf("ERROR\t%s\t%d\t%d\n", mensaje, linea, columna);
    columna += yyleng;
}
%}

%option noyywrap nounput noinput

%x COMENTARIO_BLOQUE

DIGITO    [0-9]
LETRA     [a-zA-Z_]
ID        {LETRA}({LETRA}|{DIGITO})*

SELECT    [sS][eE][lL][eE][cC][tT]
FROM      [fF][rR][oO][mM]
WHERE     [wW][hH][eE][rR][eE]
INSERT    [iI][nN][sS][eE][rR][tT]
INTO      [iI][nN][tT][oO]
VALUES    [vV][aA][lL][uU][eE][sS]
UPDATE    [uU][pP][dD][aA][tT][eE]
SET       [sS][eE][tT]
DELETE    [dD][eE][lL][eE][tT][eE]
CREATE    [cC][rR][eE][aA][tT][eE]
TABLE     [tT][aA][bB][lL][eE]
ALTER     [aA][lL][tT][eE][rR]
DROP      [dD][rR][oO][pP]

AND       [aA][nN][dD]
OR        [oO][rR]
NOT       [nN][oO][tT]
NULL      [nN][uU][lL][lL]
LIKE      [lL][iI][kK][eE]
IN        [iI][nN]
BETWEEN   [bB][eE][tT][wW][eE][eE][nN]
IS        [iI][sS]

ORDER     [oO][rR][dD][eE][rR]
BY        [bB][yY]
GROUP     [gG][rR][oO][uU][pP]
HAVING    [hH][aA][vV][iI][nN][gG]
LIMIT     [lL][iI][mM][iI][tT]
ASC       [aA][sS][cC]
DESC      [dD][eE][sS][cC]

INT       [iI][nN][tT]
INTEGER   [iI][nN][tT][eE][gG][eE][rR]
VARCHAR   [vV][aA][rR][cC][hH][aA][rR]
CHAR      [cC][hH][aA][rR]
TEXT      [tT][eE][xX][tT]
DATE      [dD][aA][tT][eE]
DECIMAL   [dD][eE][cC][iI][mM][aA][lL]
FLOAT     [fF][lL][oO][aA][tT]

%%

[ \t\r]+              { columna += yyleng; }

\n                    { linea++; columna = 1; }

"--"[^\n]*            { emitir("COMENTARIO"); }

"/*"                  { columna += yyleng; BEGIN(COMENTARIO_BLOQUE); }

<COMENTARIO_BLOQUE>"*/" {
                          columna += yyleng;
                          BEGIN(INITIAL);
                       }

<COMENTARIO_BLOQUE>\n {
                          linea++;
                          columna = 1;
                       }

<COMENTARIO_BLOQUE>.  {
                          columna += yyleng;
                       }

<COMENTARIO_BLOQUE><<EOF>> {
                          error_lexico("Comentario de bloque sin cerrar");
                          yyterminate();
                       }

{SELECT}              { emitir("PR_SELECT"); }
{FROM}                { emitir("PR_FROM"); }
{WHERE}               { emitir("PR_WHERE"); }
{INSERT}              { emitir("PR_INSERT"); }
{INTO}                { emitir("PR_INTO"); }
{VALUES}              { emitir("PR_VALUES"); }
{UPDATE}              { emitir("PR_UPDATE"); }
{SET}                 { emitir("PR_SET"); }
{DELETE}              { emitir("PR_DELETE"); }
{CREATE}              { emitir("PR_CREATE"); }
{TABLE}               { emitir("PR_TABLE"); }
{ALTER}               { emitir("PR_ALTER"); }
{DROP}                { emitir("PR_DROP"); }

{AND}                 { emitir("PR_AND"); }
{OR}                  { emitir("PR_OR"); }
{NOT}                 { emitir("PR_NOT"); }
{NULL}                { emitir("PR_NULL"); }
{LIKE}                { emitir("PR_LIKE"); }
{IN}                  { emitir("PR_IN"); }
{BETWEEN}             { emitir("PR_BETWEEN"); }
{IS}                  { emitir("PR_IS"); }

{ORDER}               { emitir("PR_ORDER"); }
{BY}                  { emitir("PR_BY"); }
{GROUP}               { emitir("PR_GROUP"); }
{HAVING}              { emitir("PR_HAVING"); }
{LIMIT}               { emitir("PR_LIMIT"); }
{ASC}                 { emitir("PR_ASC"); }
{DESC}                { emitir("PR_DESC"); }

{INT}                 { emitir("PR_INT"); }
{INTEGER}             { emitir("PR_INTEGER"); }
{VARCHAR}             { emitir("PR_VARCHAR"); }
{CHAR}                { emitir("PR_CHAR"); }
{TEXT}                { emitir("PR_TEXT"); }
{DATE}                { emitir("PR_DATE"); }
{DECIMAL}             { emitir("PR_DECIMAL"); }
{FLOAT}               { emitir("PR_FLOAT"); }

\'([^'\n]|'')*\'      { emitir("LIT_CADENA"); }

{DIGITO}+"."{DIGITO}+ { emitir("LIT_DECIMAL"); }
{DIGITO}+             { emitir("LIT_ENTERO"); }

">="                  { emitir("OP_MAYOR_IGUAL"); }
"<="                  { emitir("OP_MENOR_IGUAL"); }
"<>"                  { emitir("OP_DIFERENTE"); }
"!="                  { emitir("OP_DIFERENTE"); }
"="                   { emitir("OP_IGUAL"); }
">"                   { emitir("OP_MAYOR"); }
"<"                   { emitir("OP_MENOR"); }
"+"                   { emitir("OP_SUMA"); }
"-"                   { emitir("OP_RESTA"); }
"*"                   { emitir("OP_ASTERISCO"); }
"/"                   { emitir("OP_DIVISION"); }
"%"                   { emitir("OP_MODULO"); }

"("                   { emitir("PAREN_IZQ"); }
")"                   { emitir("PAREN_DER"); }
";"                   { emitir("PUNTO_COMA"); }
","                   { emitir("COMA"); }
"."                   { emitir("PUNTO"); }

{ID}                  { emitir("IDENTIFICADOR"); }

.                     {
                          char mensaje[100];
                          sprintf(mensaje, "Caracter no reconocido: %s", yytext);
                          error_lexico(mensaje);
                      }

%%

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");

        if (!yyin) {
            fprintf(stderr, "No se pudo abrir el archivo: %s\n", argv[1]);
            return 1;
        }
    }

    yylex();

    if (argc > 1) {
        fclose(yyin);
    }

    return 0;
}