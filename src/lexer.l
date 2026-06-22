%{
#include <stdio.h>
#include <string.h>
#include "parser.tab.h"   /* codigos de token generados por BISON */

int linea = 1;
int columna = 1;

/* Imprime un token (para la interfaz grafica) y avanza la columna. */
void emitir(const char *tipo) {
    printf("%s\t%s\t%d\t%d\n", tipo, yytext, linea, columna);
    columna += yyleng;
}

void error_lexico(const char *mensaje) {
    printf("ERROR\t%s\t%d\t%d\n", mensaje, linea, columna);
    columna += yyleng;
}

/* Emite el token para la interfaz y lo devuelve al parser de BISON. */
#define TOKEN(nombre) do { emitir(#nombre); return nombre; } while (0)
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

{SELECT}              { TOKEN(PR_SELECT); }
{FROM}                { TOKEN(PR_FROM); }
{WHERE}               { TOKEN(PR_WHERE); }
{INSERT}              { TOKEN(PR_INSERT); }
{INTO}                { TOKEN(PR_INTO); }
{VALUES}              { TOKEN(PR_VALUES); }
{UPDATE}              { TOKEN(PR_UPDATE); }
{SET}                 { TOKEN(PR_SET); }
{DELETE}              { TOKEN(PR_DELETE); }
{CREATE}              { TOKEN(PR_CREATE); }
{TABLE}               { TOKEN(PR_TABLE); }
{ALTER}               { TOKEN(PR_ALTER); }
{DROP}                { TOKEN(PR_DROP); }

{AND}                 { TOKEN(PR_AND); }
{OR}                  { TOKEN(PR_OR); }
{NOT}                 { TOKEN(PR_NOT); }
{NULL}                { TOKEN(PR_NULL); }
{LIKE}                { TOKEN(PR_LIKE); }
{BETWEEN}             { TOKEN(PR_BETWEEN); }
{IS}                  { TOKEN(PR_IS); }

{ORDER}               { TOKEN(PR_ORDER); }
{BY}                  { TOKEN(PR_BY); }
{GROUP}               { TOKEN(PR_GROUP); }
{HAVING}              { TOKEN(PR_HAVING); }
{LIMIT}               { TOKEN(PR_LIMIT); }
{ASC}                 { TOKEN(PR_ASC); }
{DESC}                { TOKEN(PR_DESC); }

{INTEGER}             { TOKEN(PR_INTEGER); }
{INT}                 { TOKEN(PR_INT); }
{VARCHAR}             { TOKEN(PR_VARCHAR); }
{CHAR}                { TOKEN(PR_CHAR); }
{TEXT}                { TOKEN(PR_TEXT); }
{DATE}                { TOKEN(PR_DATE); }
{DECIMAL}             { TOKEN(PR_DECIMAL); }
{FLOAT}               { TOKEN(PR_FLOAT); }
{IN}                  { TOKEN(PR_IN); }

\'([^'\n]|'')*\'      { TOKEN(LIT_CADENA); }

{DIGITO}+"."{DIGITO}+ { TOKEN(LIT_DECIMAL); }
{DIGITO}+             { TOKEN(LIT_ENTERO); }

">="                  { TOKEN(OP_MAYOR_IGUAL); }
"<="                  { TOKEN(OP_MENOR_IGUAL); }
"<>"                  { TOKEN(OP_DIFERENTE); }
"!="                  { TOKEN(OP_DIFERENTE); }
"="                   { TOKEN(OP_IGUAL); }
">"                   { TOKEN(OP_MAYOR); }
"<"                   { TOKEN(OP_MENOR); }
"+"                   { TOKEN(OP_SUMA); }
"-"                   { TOKEN(OP_RESTA); }
"*"                   { TOKEN(OP_ASTERISCO); }
"/"                   { TOKEN(OP_DIVISION); }
"%"                   { TOKEN(OP_MODULO); }

"("                   { TOKEN(PAREN_IZQ); }
")"                   { TOKEN(PAREN_DER); }
";"                   { TOKEN(PUNTO_COMA); }
","                   { TOKEN(COMA); }
"."                   { TOKEN(PUNTO); }

{ID}                  {
                          /* Guarda el nombre para el analisis semantico */
                          yylval.str = strdup(yytext);
                          emitir("IDENTIFICADOR");
                          return IDENTIFICADOR;
                       }

.                     {
                          char mensaje[100];
                          sprintf(mensaje, "Caracter no reconocido: %s", yytext);
                          error_lexico(mensaje);
                      }

%%
