@echo off
REM Compila el analizador lexico-sintactico (FLEX + BISON) y arranca el servidor

echo ============================================
echo  Analizador Lexico y Sintactico (FLEX/BISON)
echo ============================================

REM 1. BISON: genera parser.tab.c y parser.tab.h
echo [1/3] Generando parser con BISON...
bison -d src/parser.y -o src/parser.tab.c
if errorlevel 1 (
    echo.
    echo ERROR: Fallo BISON. Revisa la gramatica en src/parser.y
    echo Verifica que MSYS2 y BISON esten instalados y en el PATH.
    pause
    exit /b 1
)

REM 2. FLEX: genera lex.yy.c (necesita parser.tab.h)
echo [2/3] Generando lexer con FLEX...
flex -o src/lex.yy.c src/lexer.l
if errorlevel 1 (
    echo.
    echo ERROR: Fallo FLEX. Revisa las reglas en src/lexer.l
    echo Verifica que MSYS2 y FLEX esten instalados y en el PATH.
    pause
    exit /b 1
)

REM 3. GCC: compila el ejecutable final parser.exe (incluye el analizador semantico)
echo [3/3] Compilando parser.exe con GCC...
gcc -Wall -O2 -o parser.exe src/parser.tab.c src/lex.yy.c src/semantica.c
if errorlevel 1 (
    echo.
    echo ERROR: Fallo GCC al compilar parser.exe
    echo Revisa los mensajes de compilacion de arriba.
    pause
    exit /b 1
)

echo.
echo Compilacion correcta. Iniciando servidor...
echo.

python server.py
pause
