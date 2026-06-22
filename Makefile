CC    = gcc
FLEX  = flex
BISON = bison

# Compilacion completa: analizador lexico (FLEX) + sintactico (BISON)
all: parser

# Ejecutable final del analizador lexico-sintactico-semantico
parser: src/parser.tab.c src/lex.yy.c src/semantica.c
	$(CC) -Wall -O2 -o parser.exe src/parser.tab.c src/lex.yy.c src/semantica.c

# BISON genera el parser y la cabecera con los codigos de token
src/parser.tab.c src/parser.tab.h: src/parser.y
	$(BISON) -d src/parser.y -o src/parser.tab.c

# FLEX genera el lexer; necesita parser.tab.h (incluido en lexer.l)
src/lex.yy.c: src/lexer.l src/parser.tab.h
	$(FLEX) -o src/lex.yy.c src/lexer.l

run: parser
	python3 server.py

clean:
	rm -f parser.exe lexer.exe \
	      src/lex.yy.c src/parser.tab.c src/parser.tab.h
