CC   = gcc
FLEX = flex

all: lexer

lexer: src/lex.yy.c
	$(CC) -Wall -O2 -o $@ $<

src/lex.yy.c: src/lexer.l
	$(FLEX) -o $@ $<

run: lexer
	python3 server.py

clean:
	rm -f lexer lexer.exe src/lex.yy.c
