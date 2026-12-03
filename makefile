
simples: lexico.l sintatico.y
	bison -o sintatico.c sintatico.y -v -d
	flex -o lexico.c lexico.l
	gcc lexico.c sintatico.c -o simples

limpa:
	rm -f lexico.c sintatico.c sintatico.h sintatico.output simples

.PHONY: limpa
