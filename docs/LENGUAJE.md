# Subconjunto de SQL reconocido

Este analizador reconoce construcciones léxicas básicas de SQL.

Su función es separar el texto ingresado en tokens, no ejecutar consultas ni validar completamente la sintaxis.

## Palabras reservadas

El analizador reconoce palabras reservadas comunes de SQL, como:

`SELECT`, `FROM`, `WHERE`, `INSERT`, `INTO`, `VALUES`, `UPDATE`, `SET`, `DELETE`, `CREATE`, `TABLE`, `ALTER`, `DROP`

También reconoce palabras usadas en condiciones y consultas:

`AND`, `OR`, `NOT`, `NULL`, `LIKE`, `IN`, `BETWEEN`, `IS`, `ORDER`, `BY`, `GROUP`, `HAVING`, `LIMIT`, `ASC`, `DESC`

Cada palabra reservada se muestra con un token que empieza con `PR_`.

Ejemplos:

```txt
SELECT → PR_SELECT
FROM   → PR_FROM
WHERE  → PR_WHERE
INSERT → PR_INSERT
UPDATE → PR_UPDATE
DELETE → PR_DELETE
```

## Tipos de datos

El analizador reconoce algunos tipos de datos básicos usados en SQL:

`INT`, `INTEGER`, `VARCHAR`, `CHAR`, `TEXT`, `DATE`, `DECIMAL`, `FLOAT`

Ejemplos:

```txt
INT     → PR_INT
VARCHAR → PR_VARCHAR
TEXT    → PR_TEXT
DATE    → PR_DATE
```

## Identificadores

Los identificadores son nombres usados para tablas, columnas, alias u otros elementos.

Deben empezar con una letra o guion bajo.  
Después pueden tener letras, números o guiones bajos.

Ejemplos:

```sql
clientes
nombre
edad
id_cliente
total_pagar
```

Token:

```txt
IDENTIFICADOR
```

## Números

El analizador reconoce números enteros y decimales.

Ejemplos de enteros:

```sql
1
18
100
```

Token:

```txt
LIT_ENTERO
```

Ejemplos de decimales:

```sql
3.14
25.50
100.75
```

Token:

```txt
LIT_DECIMAL
```

## Cadenas de texto

Las cadenas de texto se escriben entre comillas simples.

Ejemplos:

```sql
'Juan'
'Santiago'
'Cliente activo'
```

Token:

```txt
LIT_CADENA
```

## Operadores

El analizador reconoce operadores básicos usados en SQL.

Operadores de comparación:

```txt
=   >   <   >=   <=   <>   !=
```

Ejemplos de tokens:

```txt
=  → OP_IGUAL
>  → OP_MAYOR
<  → OP_MENOR
>= → OP_MAYOR_IGUAL
<= → OP_MENOR_IGUAL
<> → OP_DIFERENTE
!= → OP_DIFERENTE
```

Operadores aritméticos:

```txt
+   -   *   /   %
```

Ejemplos:

```txt
+ → OP_SUMA
- → OP_RESTA
* → OP_ASTERISCO
/ → OP_DIVISION
% → OP_MODULO
```

## Símbolos

El analizador reconoce símbolos usados en consultas SQL.

```txt
(   )   ;   ,   .
```

Ejemplos de tokens:

```txt
( → PAREN_IZQ
) → PAREN_DER
; → PUNTO_COMA
, → COMA
. → PUNTO
```

## Comentarios

El analizador reconoce comentarios de una línea en SQL.

Ejemplo:

```sql
-- Esto es un comentario
```

Token:

```txt
COMENTARIO
```

También puede manejar comentarios de bloque:

```sql
/* comentario de bloque */
```

Si un comentario de bloque no se cierra correctamente, se marca como error léxico.

## Errores léxicos

El analizador marca como error cualquier carácter que no forme parte de las reglas definidas.

Ejemplo:

```txt
@
#
$
```

Token:

```txt
ERROR
```

## Ejemplos de prueba

### Consulta SELECT

```sql
SELECT nombre, edad
FROM clientes
WHERE edad >= 18;
```

### Consulta INSERT

```sql
INSERT INTO clientes (nombre, edad)
VALUES ('Juan Perez', 25);
```

### Consulta UPDATE

```sql
UPDATE clientes
SET edad = 26
WHERE nombre = 'Juan Perez';
```

### Consulta DELETE

```sql
DELETE FROM clientes
WHERE edad < 18;
```

### Crear tabla

```sql
CREATE TABLE clientes (
    id INT,
    nombre VARCHAR,
    edad INT,
    ciudad TEXT
);
```

## Nota

Este analizador solo realiza análisis léxico.

Esto significa que identifica tokens, pero no comprueba si la consulta SQL está completamente bien escrita a nivel sintáctico.

Por ejemplo:

```sql
HOLA MUNDO
```

Puede reconocerse como dos identificadores, porque ambas palabras cumplen la forma válida de un identificador.

Validar si eso es una consulta correcta sería trabajo de un analizador sintáctico.