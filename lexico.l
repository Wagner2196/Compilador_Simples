
/*+-------------------------------------------------------------
  |           UNIFAL - Universidade Federal de Alfenas.
  |             BACHARELADO EM CIENCIA DA COMPUTACAO.
  | Trabalho..: Funcao com retorno
  | Disciplina: Teoria de Linguagens e Compiladores
  | Professor.: Luiz Eduardo da Silva
  | Aluno.....: Gabriel Ramirez Cardoso Rodrigues - 2024.1.08.033
  |             Wagner Donizete Goncalves - 2019.1.08.047
  | Data......: 03/12/2026
  +-------------------------------------------------------------*/

/*
 * Analisador lexico da linguagem Simples.
 * O flex gera lexico.c, que e incluido em sintatico.y.
 */

%{
#include "sintatico.h"

#define TAMANHO_ATOMO 100

char atomo[TAMANHO_ATOMO];   /* lexema do ultimo identificador/numero lido */
int numeroLinha = 1;

void erro(const char *formato, ...);
void copiaAtomo(const char *texto, int tamanho);
%}

%option noyywrap nounput noinput

identificador   [a-zA-Z][a-zA-Z0-9]*
numero          [0-9]+
espaco          [ \t\r]+
novaLinha       \n

%%

"//".*              ;

 /* Palavras reservadas da linguagem Simples.
    O contexto posterior impede que uma palavra reservada
    seguida de "(" seja reconhecida como nome de funcao.
    O parenteses nao e consumido por essas regras. */

programa/"("        return T_PROGRAMA;
programa            return T_PROGRAMA;

inicio/"("          return T_INICIO;
inicio              return T_INICIO;

fimprograma/"("     return T_FIMPROGRAMA;
fimprograma         return T_FIMPROGRAMA;

leia/"("            return T_LEIA;
leia                return T_LEIA;

escreva/"("         return T_ESCREVA;
escreva             return T_ESCREVA;

se/"("              return T_SE;
se                  return T_SE;

entao/"("           return T_ENTAO;
entao               return T_ENTAO;

senao/"("           return T_SENAO;
senao               return T_SENAO;

fimse/"("           return T_FIMSE;
fimse               return T_FIMSE;

enquanto/"("        return T_ENQUANTO;
enquanto            return T_ENQUANTO;

faca/"("            return T_FACA;
faca                return T_FACA;

fimenquanto/"("     return T_FIMENQUANTO;
fimenquanto         return T_FIMENQUANTO;

fn/"("              return T_FUNCAO;
fn                  return T_FUNCAO;

fimfn/"("           return T_FIMFUNCAO;
fimfn               return T_FIMFUNCAO;

retorne/"("         return T_RETORNE;
retorne             return T_RETORNE;

inteiro/"("         return T_INTEIRO;
inteiro             return T_INTEIRO;

logico/"("          return T_LOGICO;
logico              return T_LOGICO;

V/"("               return T_VERDADEIRO;
V                   return T_VERDADEIRO;

F/"("               return T_FALSO;
F                   return T_FALSO;

e/"("               return T_E;
e                   return T_E;

ou/"("              return T_OU;
ou                  return T_OU;

nao/"("             return T_NAO;
nao                 return T_NAO;

div/"("             return T_DIV;
div                 return T_DIV;

 /* Operadores e delimitadores. */

"+"                 return T_MAIS;
"-"                 return T_MENOS;
"*"                 return T_VEZES;
">"                 return T_MAIOR;
"<"                 return T_MENOR;
"="                 return T_IGUAL;
"<-"                return T_ATRIBUICAO;
"("                 return T_ABRE;
")"                 return T_FECHA;

 /* Nome seguido de "(" sem espaco: nome de funcao (na definicao e na
    chamada). Por ser o casamento mais longo, tem prioridade sobre
    {identificador}. O "(" ja foi consumido e nao entra no atomo. */

{identificador}"("   {
                        copiaAtomo(yytext, yyleng - 1);
                        return T_NOME_FUNCAO;
                    }

{identificador}     {
                        copiaAtomo(yytext, yyleng);
                        return T_IDENTIFICADOR;
                    }

{numero}            {
                        copiaAtomo(yytext, yyleng);
                        return T_NUMERO;
                    }

{espaco}            ;
{novaLinha}         numeroLinha++;
.                   erro("simbolo '%s' invalido", yytext);

%%

/* Guarda em "atomo" os "tamanho" primeiros caracteres do lexema. */
void copiaAtomo(const char *texto, int tamanho) {
    if (tamanho >= TAMANHO_ATOMO)
        erro("identificador ou numero muito longo: '%s'", texto);

    strncpy(atomo, texto, tamanho);
    atomo[tamanho] = '\0';
}
