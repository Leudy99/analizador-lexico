# Analizador Léxico, Sintáctico y Semántico en FLEX/BISON

Este proyecto es un analizador **léxico, sintáctico y semántico** creado con FLEX y BISON.

El analizador trabaja con consultas básicas de SQL. La parte **léxica** (FLEX) identifica las partes principales del texto —palabras reservadas, identificadores, números, operadores, símbolos, cadenas de texto y comentarios—; la parte **sintáctica** (BISON) valida que la secuencia de tokens forme consultas SQL correctas; y la parte **semántica** (C) comprueba que las tablas y columnas usadas existan en un esquema fijo (tabla de símbolos), sin base de datos real.

## Objetivo

Crear una aplicación gráfica que analice código SQL básico usando FLEX y BISON, mostrando los tokens encontrados, si la consulta es sintácticamente válida y si es semánticamente correcta.

## Funcionamiento

El usuario escribe una consulta SQL en la pantalla principal.

Luego presiona el botón de analizar.

El sistema procesa el texto ingresado y muestra:

- los **tokens** encontrados (análisis léxico) en una tabla,
- el **resultado sintáctico**: si la consulta es válida o tiene un error de sintaxis,
- el **resultado semántico**: si las tablas y columnas existen en el esquema,
- los **errores** léxicos, sintácticos y semánticos de forma clara.

El flujo es: `index.html → server.py → parser.exe`.

## Archivos principales

`src/lexer.l`  
Contiene las reglas del analizador léxico (FLEX). Entrega los tokens al parser.

`src/parser.y`  
Contiene la gramática del analizador sintáctico (BISON) y las acciones semánticas.

`src/semantica.c` y `src/semantica.h`  
Contienen el analizador semántico: la tabla de símbolos (esquema fijo) y las validaciones.

`parser.exe`  
Es el ejecutable generado a partir de FLEX + BISON + C. Es el motor del analizador.

`index.html`  
Es la pantalla gráfica donde el usuario escribe la consulta SQL.

`server.py`  
Conecta la interfaz gráfica con el analizador (ejecuta `parser.exe`).

`iniciar.bat`  
Archivo utilizado para iniciar la aplicación.

`docs/LENGUAJE.md`  
Contiene la documentación de los tokens reconocidos (análisis léxico).

`docs/GRAMATICA.md`  
Contiene la gramática reconocida por el parser (análisis sintáctico).

`docs/SEMANTICA.md`  
Contiene las reglas y el esquema del análisis semántico.

## Compilación

Necesitas FLEX, BISON y GCC instalados (por ejemplo, vía MSYS2 en Windows).

```sh
bison -d src/parser.y -o src/parser.tab.c
flex -o src/lex.yy.c src/lexer.l
gcc src/parser.tab.c src/lex.yy.c src/semantica.c -o parser.exe
```

O simplemente con `make`. En Windows también puedes usar `iniciar.bat`, que compila y arranca el servidor. Luego inicia la aplicación con `python server.py`.

## Ejemplo de código analizado

```sql
SELECT nombre, edad
FROM clientes
WHERE edad >= 18;
```

En este ejemplo, el analizador puede reconocer palabras reservadas como `SELECT`, `FROM` y `WHERE`, identificadores como `nombre`, `edad` y `clientes`, números como `18`, operadores como `>=`, y símbolos como `,` y `;`.

## Nota

El archivo `parser.exe` no abre una ventana gráfica por sí solo.  
Este funciona como el motor del analizador léxico, sintáctico y semántico.

La parte visual del proyecto está en la interfaz gráfica.

## Autor

Nombre: Leudy Luna  
Matrícula: 1-18-0585  

Proyecto académico — Analizador Léxico, Sintáctico y Semántico en FLEX/BISON
