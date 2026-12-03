
#include <stdio.h>
#include <string.h>

void yyerror(const char *);

/*-----------------------------------
 * Tipos de dados
 *-----------------------------------*/

enum {
    INT = 10,
    LOG = 20
};

/*-----------------------------------
 * Estrutura da Tabela de Simbolos
 *-----------------------------------*/

#define TAMTAB 100

typedef struct {
    char nome[30];
    int tipo;
    int end;
} tiptab;

tiptab elemtab, tabsimb[TAMTAB];
int topotab = -1;

/*-----------------------------------
 * Insercao de simbolos
 *-----------------------------------*/

void inseresimbolo(tiptab elem)
{
    int i;

    if (topotab >= TAMTAB - 1) {
        yyerror("Tabela de simbolos cheia");
        return;
    }

    for (i = topotab;
         i >= 0 && strcmp(elem.nome, tabsimb[i].nome) != 0;
         i--)
        ;

    if (i != -1) {
        yyerror("Identificador duplicado");
        return;
    }

    tabsimb[++topotab] = elem;
}

/*-----------------------------------
 * Busca de simbolos
 *-----------------------------------*/

int buscasimbolo(char *nome)
{
    int i;

    for (i = topotab;
         i >= 0 && strcmp(nome, tabsimb[i].nome) != 0;
         i--)
        ;

    if (i == -1) {
        yyerror("Identificador nao encontrado");
    }

    return i;
}

/*-----------------------------------
 * Exibicao da tabela
 *-----------------------------------*/

void mostratabela()
{
    printf("%10s %3s %3s\n", "Nome", "Tipo", "End");

    for (int i = 0; i <= topotab; i++) {
        printf("%10s %3d %3d\n",
               tabsimb[i].nome,
               tabsimb[i].tipo,
               tabsimb[i].end);
    }
}

/*-----------------------------------
 * Estrutura da Pilha Semantica
 *-----------------------------------*/

#define TAMPILHA 100

struct {
    int valor;
    char tipo;
} Pilha[TAMPILHA];

int topo = -1;

/*-----------------------------------
 * Empilhar
 *-----------------------------------*/

void empilha(int valor, char tipo)
{
    if (topo >= TAMPILHA - 1) {
        yyerror("Pilha Cheia");
        return;
    }

    Pilha[++topo].valor = valor;
    Pilha[topo].tipo = tipo;
}

/*-----------------------------------
 * Desempilhar
 *-----------------------------------*/

int desempilha(char tipo)
{
    if (topo == -1) {
        yyerror("Pilha Vazia");
        return -1;
    }

    if (Pilha[topo].tipo != tipo) {
        yyerror("Tipo diferente no desempilha");
        return -1;
    }

    return Pilha[topo--].valor;
}

/*-----------------------------------
 * Verificacao de tipos
 *-----------------------------------*/

void testatipo(int tipo1, int tipo2, int ret)
{
    int t2 = desempilha('t');
    int t1 = desempilha('t');

    if (t1 != tipo1 || t2 != tipo2) {
        yyerror("Incompatibilidade de tipo!");
        return;
    }

    empilha(ret, 't');
}

/*-----------------------------------
 * Exibicao da pilha
 *-----------------------------------*/

void mostrapilha()
{
    printf("Pilha = [");

    for (int i = topo; i >= 0; i--)
        printf("(%d,%c) ", Pilha[i].valor, Pilha[i].tipo);

    printf("]\n");
}
