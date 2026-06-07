# Analizador Léxico en FLEX

Este proyecto es un analizador léxico creado con FLEX.

El analizador trabaja con consultas básicas de SQL y permite identificar sus partes principales, como palabras reservadas, identificadores, números, operadores, símbolos, cadenas de texto y comentarios.

## Objetivo

Crear una aplicación gráfica que analice código SQL básico usando FLEX y muestre los tokens encontrados.

## Funcionamiento

El usuario escribe una consulta SQL en la pantalla principal.

Luego presiona el botón de analizar.

El sistema procesa el texto ingresado y muestra los tokens encontrados en una tabla.

## Archivos principales

`src/lexer.l`  
Contiene las reglas del analizador léxico.

`lexer.exe`  
Es el ejecutable generado a partir del analizador hecho en FLEX.

`index.html`  
Es la pantalla gráfica donde el usuario escribe la consulta SQL.

`server.py`  
Conecta la interfaz gráfica con el analizador.

`iniciar.bat`  
Archivo utilizado para iniciar la aplicación.

`docs/LENGUAJE.md`  
Contiene la documentación de los tokens reconocidos.

## Ejemplo de código analizado

```sql
SELECT nombre, edad
FROM clientes
WHERE edad >= 18;
```

En este ejemplo, el analizador puede reconocer palabras reservadas como `SELECT`, `FROM` y `WHERE`, identificadores como `nombre`, `edad` y `clientes`, números como `18`, operadores como `>=`, y símbolos como `,` y `;`.

## Nota

El archivo `lexer.exe` no abre una ventana gráfica por sí solo.  
Este funciona como el motor del analizador léxico.

La parte visual del proyecto está en la interfaz gráfica.

## Autor

Nombre: Leudy Luna  
Matrícula: 1-18-0585  

Proyecto académico — Analizador Léxico en FLEX