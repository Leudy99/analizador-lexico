@echo off
REM Compila el lexer si no existe y arranca el servidor

if not exist "lexer.exe" (
    echo Compilando el lexer...
    flex -o src/lex.yy.c src/lexer.l
    if errorlevel 1 (
        echo Error al ejecutar FLEX. Revisa que MSYS2 este instalado.
        pause
        exit /b 1
    )
    gcc -Wall -O2 -o lexer.exe src/lex.yy.c
    if errorlevel 1 (
        echo Error al compilar con GCC.
        pause
        exit /b 1
    )
)

python server.py
pause
