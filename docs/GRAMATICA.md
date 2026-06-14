# Gramática del Analizador Sintáctico (BISON)

Este documento describe la gramática que valida el analizador sintáctico
construido con **BISON**. El analizador léxico (FLEX) entrega los tokens al
parser; el parser comprueba que la secuencia de tokens forme consultas SQL
correctas.

El parser reconoce un **programa**, que es una o más sentencias terminadas en
punto y coma (`;`).

## Sentencias soportadas

- `SELECT`
- `INSERT`
- `UPDATE`
- `DELETE`
- `CREATE TABLE`

## Reglas (notación BNF)

```bnf
programa          ::= lista_sentencias

lista_sentencias  ::= sentencia
                    | lista_sentencias sentencia

sentencia         ::= select_stmt  ";"
                    | insert_stmt  ";"
                    | update_stmt  ";"
                    | delete_stmt  ";"
                    | create_stmt  ";"

; ---------- SELECT ----------
select_stmt       ::= "SELECT" lista_columnas "FROM" IDENTIFICADOR where_opt

lista_columnas    ::= "*"
                    | columnas

columnas          ::= columna
                    | columnas "," columna

columna           ::= IDENTIFICADOR

; ---------- INSERT ----------
insert_stmt       ::= "INSERT" "INTO" IDENTIFICADOR "(" columnas ")"
                      "VALUES" "(" lista_valores ")"

lista_valores     ::= valor
                    | lista_valores "," valor

valor             ::= LIT_ENTERO
                    | LIT_DECIMAL
                    | LIT_CADENA
                    | "NULL"

; ---------- UPDATE ----------
update_stmt       ::= "UPDATE" IDENTIFICADOR "SET" lista_asignaciones where_opt

lista_asignaciones ::= asignacion
                    | lista_asignaciones "," asignacion

asignacion        ::= IDENTIFICADOR "=" valor

; ---------- DELETE ----------
delete_stmt       ::= "DELETE" "FROM" IDENTIFICADOR where_opt

; ---------- CREATE TABLE ----------
create_stmt       ::= "CREATE" "TABLE" IDENTIFICADOR "(" lista_definiciones ")"

lista_definiciones ::= definicion
                    | lista_definiciones "," definicion

definicion        ::= IDENTIFICADOR tipo_dato

tipo_dato         ::= "INT" | "INTEGER" | "VARCHAR" | "CHAR"
                    | "TEXT" | "DATE" | "DECIMAL" | "FLOAT"

; ---------- Cláusula WHERE (opcional) ----------
where_opt         ::= /* vacío */
                    | "WHERE" condicion

condicion         ::= comparacion
                    | condicion "AND" condicion
                    | condicion "OR" condicion
                    | "(" condicion ")"

comparacion       ::= operando operador operando

operando          ::= IDENTIFICADOR
                    | LIT_ENTERO
                    | LIT_DECIMAL
                    | LIT_CADENA

operador          ::= "=" | ">" | "<" | ">=" | "<=" | "<>"
```

## Precedencia

Los conectores lógicos de las condiciones usan precedencia para evitar
ambigüedad:

- `AND` tiene mayor precedencia que `OR`.
- Ambos son asociativos por la izquierda (`%left`).

## Consultas válidas de ejemplo

```sql
SELECT nombre, edad FROM clientes;
SELECT nombre FROM clientes WHERE edad >= 18;
INSERT INTO clientes (nombre, edad) VALUES ('Juan', 25);
UPDATE clientes SET edad = 26 WHERE nombre = 'Juan';
DELETE FROM clientes WHERE edad < 18;
```

## Resultado del análisis

El parser emite, además de los tokens léxicos, una línea con el resultado
sintáctico:

- `@@OK` — la(s) consulta(s) son válidas.
- `@@ERROR\tMENSAJE\tLINEA` — hubo un error de sintaxis.

El servidor (`server.py`) interpreta esas líneas y la interfaz (`index.html`)
muestra el resultado como un mensaje de **sintaxis válida** o **error de
sintaxis**.

## Nota

La gramática valida la **estructura** de la consulta, no su semántica. Por
ejemplo, no comprueba que una columna exista en la tabla ni que los tipos de
datos sean compatibles; eso correspondería a un analizador semántico.
