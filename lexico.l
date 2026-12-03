
identificador [a-zA-Z]([a-zA-Z0-9])*
numero        [0-9]+
espaco        [ \t\r]+
novalinha     [\n]

%x coment

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sintatico.h"

int nlin = 1;
char atomo[30];

%}

%%

programa      { return T_PROG; }
inicio        { return T_INICIO; }
fimprograma   { return T_FIM; }

leia          { return T_LEIA; }
escreva       { return T_ESCREVA; }

se            { return T_SE; }
entao         { return T_ENTAO; }
senao         { return T_SENAO; }
fimse         { return T_FIMSE; }

enquanto      { return T_ENQTO; }
faca          { return T_FACA; }
fimenquanto   { return T_FIMENQTO; }

inteiro       { return T_INTEIRO; }
logico        { return T_LOGICO; }

"+"           { return T_MAIS; }
"-"           { return T_MENOS; }
"*"           { return T_VEZES; }
div           { return T_DIV; }

">"           { return T_MAIOR; }
"<"           { return T_MENOR; }
"="           { return T_IGUAL; }

e             { return T_E; }
ou            { return T_OU; }
nao           { return T_NAO; }

"<-"          { return T_ATRIB; }
"("           { return T_ABRE; }
")"           { return T_FECHA; }

"V"           { return T_V; }
"F"           { return T_F; }

"//".*        ;
"/*"          BEGIN(coment);
<coment>"*/"  BEGIN(INITIAL);
<coment>.     ;
<coment>\n    nlin++;

<coment><<EOF>> {
    fprintf(stderr,
        "Erro: comentario nao fechado. Linha %d\n", nlin);
    exit(10);
}

{identificador} {
    if (yyleng >= sizeof(atomo)) {
        fprintf(stderr,
            "Erro lexico na linha %d: identificador muito longo\n",
            nlin);
        exit(10);
    }

    strcpy(atomo, yytext);
    return T_IDENTIF;
}

{numero} {
    if (yyleng >= sizeof(atomo)) {
        fprintf(stderr,
            "Erro lexico na linha %d: numero muito longo\n",
            nlin);
        exit(10);
    }

    strcpy(atomo, yytext);
    return T_NUMERO;
}

{espaco}        ;
{novalinha}     nlin++;

. {
    fprintf(stderr,
        "Erro lexico na linha %d: %s\n", nlin, yytext);
    exit(10);
}

%%

int yywrap(void) {
    return 1;
}
