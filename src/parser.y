%{
/*
 * Analizador Sintactico y Semantico de SQL basico (BISON).
 *
 * Reutiliza el analizador lexico de FLEX (src/lexer.l). El lexer entrega
 * los tokens a este parser y, al mismo tiempo, imprime cada token para que
 * la interfaz grafica siga mostrando el analisis lexico.
 *
 * Tras validar la SINTAXIS, se ejecuta el analisis SEMANTICO (src/semantica.c)
 * usando una tabla de simbolos fija (sin base de datos real).
 *
 * Salida del programa:
 *   - Una linea por token:  TIPO\tLEXEMA\tLINEA\tCOLUMNA
 *   - Resultado sintactico:
 *         @@OK                          (sintaxis valida)
 *         @@ERROR\tMENSAJE\tLINEA       (error sintactico)
 *   - Resultado semantico (solo si la sintaxis es valida):
 *         @@SEM_OK                      (semantica valida)
 *         @@SEM_ERROR\tMENSAJE          (error semantico)
 */
#include <stdio.h>
#include <stdlib.h>
#include "semantica.h"

extern int linea;          /* contador de lineas definido en lexer.l */
extern int yylex(void);
extern FILE *yyin;

void yyerror(const char *s);
%}

%union {
    char *str;   /* texto de identificadores (nombres de tabla/columna) */
}

/* Precedencia para los conectores logicos de las condiciones */
%left PR_OR
%left PR_AND

/* Palabras reservadas */
%token PR_SELECT PR_FROM PR_WHERE PR_INSERT PR_INTO PR_VALUES
%token PR_UPDATE PR_SET PR_DELETE PR_CREATE PR_TABLE PR_ALTER PR_DROP
%token PR_AND PR_OR PR_NOT PR_NULL PR_LIKE PR_IN PR_BETWEEN PR_IS
%token PR_ORDER PR_BY PR_GROUP PR_HAVING PR_LIMIT PR_ASC PR_DESC

/* Tipos de datos */
%token PR_INT PR_INTEGER PR_VARCHAR PR_CHAR PR_TEXT PR_DATE PR_DECIMAL PR_FLOAT

/* Literales e identificadores */
%token <str> IDENTIFICADOR
%token LIT_ENTERO LIT_DECIMAL LIT_CADENA

/* Operadores */
%token OP_IGUAL OP_MAYOR OP_MENOR OP_MAYOR_IGUAL OP_MENOR_IGUAL OP_DIFERENTE
%token OP_SUMA OP_RESTA OP_ASTERISCO OP_DIVISION OP_MODULO

/* Simbolos */
%token PAREN_IZQ PAREN_DER PUNTO_COMA COMA PUNTO

%%

/* Un programa es una o mas sentencias terminadas en punto y coma */
programa
    : lista_sentencias
    ;

lista_sentencias
    : sentencia
    | lista_sentencias sentencia
    ;

sentencia
    : select_stmt PUNTO_COMA
    | insert_stmt PUNTO_COMA
    | update_stmt PUNTO_COMA
    | delete_stmt PUNTO_COMA
    | create_stmt PUNTO_COMA
    ;

/* ---------- SELECT ---------- */
select_stmt
    : { sem_reset(); }
      PR_SELECT lista_columnas PR_FROM IDENTIFICADOR where_opt
      { sem_set_tabla($5); sem_validar(); }
    ;

lista_columnas
    : OP_ASTERISCO
    | columnas
    ;

columnas
    : columna
    | columnas COMA columna
    ;

columna
    : IDENTIFICADOR   { sem_add_columna($1); }
    ;

/* ---------- INSERT ---------- */
insert_stmt
    : { sem_reset(); }
      PR_INSERT PR_INTO IDENTIFICADOR PAREN_IZQ columnas PAREN_DER
      PR_VALUES PAREN_IZQ lista_valores PAREN_DER
      { sem_set_tabla($4); sem_validar_insert(); }
    ;

lista_valores
    : valor
    | lista_valores COMA valor
    ;

valor
    : LIT_ENTERO    { sem_inc_valor(); }
    | LIT_DECIMAL   { sem_inc_valor(); }
    | LIT_CADENA    { sem_inc_valor(); }
    | PR_NULL       { sem_inc_valor(); }
    ;

/* ---------- UPDATE ---------- */
update_stmt
    : { sem_reset(); }
      PR_UPDATE IDENTIFICADOR PR_SET lista_asignaciones where_opt
      { sem_set_tabla($3); sem_validar(); }
    ;

lista_asignaciones
    : asignacion
    | lista_asignaciones COMA asignacion
    ;

asignacion
    : IDENTIFICADOR OP_IGUAL valor   { sem_add_columna($1); }
    ;

/* ---------- DELETE ---------- */
delete_stmt
    : { sem_reset(); }
      PR_DELETE PR_FROM IDENTIFICADOR where_opt
      { sem_set_tabla($4); sem_validar(); }
    ;

/* ---------- CREATE TABLE ---------- */
create_stmt
    : PR_CREATE PR_TABLE IDENTIFICADOR PAREN_IZQ lista_definiciones PAREN_DER
    ;

lista_definiciones
    : definicion
    | lista_definiciones COMA definicion
    ;

definicion
    : IDENTIFICADOR tipo_dato
    ;

tipo_dato
    : PR_INT
    | PR_INTEGER
    | PR_VARCHAR
    | PR_CHAR
    | PR_TEXT
    | PR_DATE
    | PR_DECIMAL
    | PR_FLOAT
    ;

/* ---------- Clausula WHERE (opcional) ---------- */
where_opt
    : /* vacio */
    | PR_WHERE condicion
    ;

condicion
    : comparacion
    | condicion PR_AND condicion
    | condicion PR_OR condicion
    | PAREN_IZQ condicion PAREN_DER
    ;

comparacion
    : operando operador operando
    ;

operando
    : IDENTIFICADOR   { sem_add_columna($1); }
    | LIT_ENTERO
    | LIT_DECIMAL
    | LIT_CADENA
    ;

operador
    : OP_IGUAL
    | OP_MAYOR
    | OP_MENOR
    | OP_MAYOR_IGUAL
    | OP_MENOR_IGUAL
    | OP_DIFERENTE
    ;

%%

void yyerror(const char *s) {
    /* yychar es el token de lookahead actual (global en BISON no-reentrante).
     * Si vale 0 (YYEOF), el error ocurrio al final de la entrada: lo mas
     * comun es que falte el punto y coma ';' que cierra la consulta. */
    if (yychar == 0) {
        printf("@@ERROR\tFalta el punto y coma ';' al final de la consulta\t%d\n",
               linea);
    } else {
        printf("@@ERROR\t%s\t%d\n", s, linea);
    }
}

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            fprintf(stderr, "No se pudo abrir el archivo: %s\n", argv[1]);
            return 1;
        }
    }

    int resultado = yyparse();

    if (resultado == 0) {
        /* Sintaxis valida */
        printf("@@OK\n");

        /* Resultado del analisis semantico */
        if (sem_hay_error) {
            printf("@@SEM_ERROR\t%s\n", sem_mensaje);
        } else {
            printf("@@SEM_OK\n");
        }
    }

    if (argc > 1) {
        fclose(yyin);
    }

    return 0;
}
