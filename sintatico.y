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
 * Analisador sintatico da linguagem Simples com traducao dirigida pela
 * sintaxe para o codigo da MVS (Maquina Virtual Simples). As acoes
 * semanticas fazem a verificacao de tipos e geram o codigo em uma unica
 * passada sobre o programa fonte.
 */

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "lexico.c"
#include "utils.c"

#define TAMANHO_NOME_ARQUIVO 256

int rotulo = 0;               /* ultimo rotulo usado; L0 e reservado para o desvio sobre as funcoes */
int tipo;                     /* ultimo tipo reconhecido pela regra "tipo" */
int quantidadeVariaveis = 0;  /* variaveis declaradas no escopo atual (global ou da funcao) */
%}

%token T_PROGRAMA
%token T_INICIO
%token T_FIMPROGRAMA
%token T_LEIA
%token T_ESCREVA
%token T_SE
%token T_ENTAO
%token T_SENAO
%token T_FIMSE
%token T_ENQUANTO
%token T_FACA
%token T_FIMENQUANTO
%token T_FUNCAO
%token T_FIMFUNCAO
%token T_RETORNE
%token T_INTEIRO
%token T_LOGICO
%token T_VERDADEIRO
%token T_FALSO
%token T_E
%token T_OU
%token T_NAO
%token T_MAIS
%token T_MENOS
%token T_VEZES
%token T_DIV
%token T_MAIOR
%token T_MENOR
%token T_IGUAL
%token T_ATRIBUICAO
%token T_ABRE
%token T_FECHA
%token T_IDENTIFICADOR
%token T_NOME_FUNCAO
%token T_NUMERO

%start programa

%left T_E T_OU
%left T_IGUAL
%left T_MAIOR T_MENOR
%left T_MAIS T_MENOS
%left T_VEZES T_DIV

%%

programa
    : cabecalho variaveis
        {
            /* a quantidade de globais fica na pilha ate o fim do programa,
               pois quantidadeVariaveis sera reutilizada por cada funcao */
            empilha(quantidadeVariaveis);
            if (quantidadeVariaveis)
                fprintf(yyout, "\tAMEM\t%d\n", quantidadeVariaveis);
        }
      rotinas T_INICIO lista_comandos T_FIMPROGRAMA
        {
            int quantidadeGlobais = desempilha();

            if (quantidadeGlobais)
                fprintf(yyout, "\tDMEM\t%d\n", quantidadeGlobais);
            fprintf(yyout, "\tFIMP\n");
        }
    ;

cabecalho
    : T_PROGRAMA T_IDENTIFICADOR
        { fprintf(yyout, "\tINPP\n"); }
    ;

variaveis
    : /* vazio */
    | declaracao_variaveis
    ;

declaracao_variaveis
    : declaracao_variaveis tipo lista_variaveis
    | tipo lista_variaveis
    ;

tipo
    : T_INTEIRO
        { tipo = INTEIRO; }
    | T_LOGICO
        { tipo = LOGICO; }
    ;

lista_variaveis
    : lista_variaveis variavel
    | variavel
    ;

variavel
    : T_IDENTIFICADOR
        { insereSimbolo(atomo, VARIAVEL, tipo, quantidadeVariaveis++); }
    ;

/*--------------------------------------------------------------
 * Funcoes: o codigo delas fica antes do programa principal, que
 * as "pula" com DSVS L0. Programas sem funcoes nao geram esse desvio.
 *--------------------------------------------------------------*/

rotinas
    : /* vazio */
    |
        { fprintf(yyout, "\tDSVS\tL0\n"); }
      lista_funcoes
        { fprintf(yyout, "L0\tNADA\n"); }
    ;

lista_funcoes
    : lista_funcoes funcao
    | funcao
    ;

funcao
    : T_FUNCAO tipo T_NOME_FUNCAO
        {
            iniciaFuncao(atomo, tipo, ++rotulo);
            fprintf(yyout, "L%d\tENSP\n", rotulo);
        }
      lista_parametros T_FECHA
        {
            ajustaEnderecosParametros();
            quantidadeVariaveis = 0;
        }
      variaveis
        {
            if (quantidadeVariaveis)
                fprintf(yyout, "\tAMEM\t%d\n", quantidadeVariaveis);
        }
           T_INICIO lista_comandos T_FIMFUNCAO
        {
            if (!$11)
                erro("a funcao '%s' pode terminar sem retornar um valor",
                     tabelaSimbolos[funcaoAtual].identificador);

            finalizaFuncao();
        }
    ;

/* parametros sao passados somente por valor */
lista_parametros
    : /* vazio */
    | lista_parametros parametro
    ;

parametro
    : tipo T_IDENTIFICADOR
        { insereParametro(atomo, tipo); }
    ;

/*--------------------------------------------------------------
 * Comandos
 *--------------------------------------------------------------*/

lista_comandos
    : /* vazio */
        { $$ = 0; }
    | lista_comandos comando
        { $$ = $1 || $2; }
    ;
comando
    : leitura
        { $$ = 0; }
    | escrita
        { $$ = 0; }
    | repeticao
        { $$ = 0; }
    | selecao
        { $$ = $1; }
    | atribuicao
        { $$ = 0; }
    | retorno
        { $$ = 1; }
    ;

leitura
    : T_LEIA T_IDENTIFICADOR
        {
            int posicao = buscaVariavel(atomo);

            fprintf(yyout, "\tLEIA\n");
            geraArmazenaValor(posicao);
        }
    ;

escrita
    : T_ESCREVA expressao
        {
            desempilha();
            fprintf(yyout, "\tESCR\n");
        }
    ;

repeticao
    : T_ENQUANTO
        {
            fprintf(yyout, "L%d\tNADA\n", ++rotulo);
            empilha(rotulo);
        }
      expressao T_FACA
        {
            desempilhaTipoLogico("a condicao do enquanto");
            fprintf(yyout, "\tDSVF\tL%d\n", ++rotulo);
            empilha(rotulo);
        }
      lista_comandos T_FIMENQUANTO
        {
            int rotuloFim = desempilha();
            int rotuloInicio = desempilha();

            fprintf(yyout, "\tDSVS\tL%d\n", rotuloInicio);
            fprintf(yyout, "L%d\tNADA\n", rotuloFim);
        }
    ;

selecao
    : T_SE expressao
        {
            desempilhaTipoLogico("a condicao do se");
            fprintf(yyout, "\tDSVF\tL%d\n", ++rotulo);
            empilha(rotulo);
        }
      T_ENTAO lista_comandos T_SENAO
        {
            int rotuloSenao = desempilha();

            fprintf(yyout, "\tDSVS\tL%d\n", ++rotulo);
            empilha(rotulo);
            fprintf(yyout, "L%d\tNADA\n", rotuloSenao);
        }
      lista_comandos T_FIMSE
        {
            fprintf(yyout, "L%d\tNADA\n", desempilha());
            $$ = $5 && $8;
        }
    ;
atribuicao
    : T_IDENTIFICADOR
        { empilha(buscaVariavel(atomo)); }
      T_ATRIBUICAO expressao
        {
            int tipoExpressao = desempilha();
            int posicao = desempilha();

            if (tipoExpressao != tabelaSimbolos[posicao].tipo)
                erro("incompatibilidade de tipos na atribuicao a '%s'",
                     tabelaSimbolos[posicao].identificador);
            geraArmazenaValor(posicao);
        }
    ;

/* retorne: guarda o valor no espaco de retorno, libera as variaveis
   locais e volta para quem chamou, descartando os parametros */
retorno
    : T_RETORNE expressao
        {
            int tipoExpressao = desempilha();

            if (funcaoAtual == -1)
                erro("o comando retorne so pode ser usado dentro de uma funcao");
            if (tipoExpressao != tabelaSimbolos[funcaoAtual].tipo)
                erro("incompatibilidade de tipos: a funcao '%s' deve retornar %s, mas a expressao e %s",
                     tabelaSimbolos[funcaoAtual].identificador,
                     nomeTipo(tabelaSimbolos[funcaoAtual].tipo), nomeTipo(tipoExpressao));
            fprintf(yyout, "\tARZL\t%d\n", enderecoValorRetorno());
            if (quantidadeVariaveis)
                fprintf(yyout, "\tDMEM\t%d\n", quantidadeVariaveis);
            fprintf(yyout, "\tRTSP\t%d\n", tabelaSimbolos[funcaoAtual].numeroParametros);
        }
    ;

/*--------------------------------------------------------------
 * Expressoes: o tipo de cada subexpressao e empilhado na pilha
 * semantica para que o operador (ou comando) possa conferi-lo.
 *--------------------------------------------------------------*/

expressao
    : expressao T_VEZES expressao
        {
            testaTipo(INTEIRO, INTEIRO);
            fprintf(yyout, "\tMULT\n");
        }
    | expressao T_DIV expressao
        {
            testaTipo(INTEIRO, INTEIRO);
            fprintf(yyout, "\tDIVI\n");
        }
    | expressao T_MAIS expressao
        {
            testaTipo(INTEIRO, INTEIRO);
            fprintf(yyout, "\tSOMA\n");
        }
    | expressao T_MENOS expressao
        {
            testaTipo(INTEIRO, INTEIRO);
            fprintf(yyout, "\tSUBT\n");
        }
    | expressao T_MAIOR expressao
        {
            testaTipo(INTEIRO, LOGICO);
            fprintf(yyout, "\tCMMA\n");
        }
    | expressao T_MENOR expressao
        {
            testaTipo(INTEIRO, LOGICO);
            fprintf(yyout, "\tCMME\n");
        }
    | expressao T_IGUAL expressao
        {
            testaTipo(INTEIRO, LOGICO);
            fprintf(yyout, "\tCMIG\n");
        }
    | expressao T_E expressao
        {
            testaTipo(LOGICO, LOGICO);
            fprintf(yyout, "\tCONJ\n");
        }
    | expressao T_OU expressao
        {
            testaTipo(LOGICO, LOGICO);
            fprintf(yyout, "\tDISJ\n");
        }
    | termo
    ;

termo
    : T_IDENTIFICADOR
        {
            int posicao = buscaVariavel(atomo);

            geraCarregaValor(posicao);
            empilha(tabelaSimbolos[posicao].tipo);
        }
    | T_NUMERO
        {
            fprintf(yyout, "\tCRCT\t%s\n", atomo);
            empilha(INTEIRO);
        }
    | T_VERDADEIRO
        {
            fprintf(yyout, "\tCRCT\t1\n");
            empilha(LOGICO);
        }
    | T_FALSO
        {
            fprintf(yyout, "\tCRCT\t0\n");
            empilha(LOGICO);
        }
    | T_NAO termo
        {
            desempilhaTipoLogico("o operando do nao");
            fprintf(yyout, "\tNEGA\n");
            empilha(LOGICO);
        }
    | T_ABRE expressao T_FECHA
    | chamada_funcao
    ;

/*--------------------------------------------------------------
 * Chamada de funcao: reserva o espaco do valor de retorno (AMEM 1),
 * empilha os argumentos, salva o endereco de retorno (SVCP) e desvia
 * para o rotulo da funcao. Durante a leitura dos argumentos, a pilha
 * semantica guarda [posicao da funcao][quantidade de argumentos lidos].
 *--------------------------------------------------------------*/

chamada_funcao
    : T_NOME_FUNCAO
        {
            int posicao = buscaFuncao(atomo);

            fprintf(yyout, "\tAMEM\t1\n");
            empilha(posicao);
            empilha(0);
        }
      lista_argumentos T_FECHA
        {
            int quantidadeArgumentos = desempilha();
            int posicao = desempilha();

            verificaQuantidadeArgumentos(posicao, quantidadeArgumentos);
            fprintf(yyout, "\tSVCP\n");
            fprintf(yyout, "\tDSVS\tL%d\n", tabelaSimbolos[posicao].rotulo);
            empilha(tabelaSimbolos[posicao].tipo);
        }
    ;

lista_argumentos
    : /* vazio */
    | lista_argumentos argumento
    ;

argumento
    : expressao
        {
            int tipoArgumento = desempilha();
            int quantidadeArgumentos = desempilha();
            int posicao = desempilha();

            verificaArgumento(posicao, quantidadeArgumentos, tipoArgumento);
            empilha(posicao);
            empilha(quantidadeArgumentos + 1);
        }
    ;

%%

/* Uso: ./simples nomeprograma[.simples]  ->  gera nomeprograma.mvs */
int main(int argc, char *argv[]) {
    const char *extensaoFonte = ".simples";
    char nomeBase[TAMANHO_NOME_ARQUIVO];
    char nomeEntrada[TAMANHO_NOME_ARQUIVO + 16];
    char nomeSaida[TAMANHO_NOME_ARQUIVO + 16];
    size_t tamanhoNome, tamanhoExtensao = strlen(extensaoFonte);

    if (argc < 2) {
        printf("\nCompilador Simples\n\n\tUso: ./simples nomeprograma[.simples]\n\n");
        return EXIT_FAILURE;
    }
    if (strlen(argv[1]) >= TAMANHO_NOME_ARQUIVO) {
        fprintf(stderr, "Nome de arquivo muito longo: %s\n", argv[1]);
        return EXIT_FAILURE;
    }

    /* aceita o nome com ou sem a extensao .simples */
    strcpy(nomeBase, argv[1]);
    tamanhoNome = strlen(nomeBase);
    if (tamanhoNome > tamanhoExtensao &&
        strcmp(nomeBase + tamanhoNome - tamanhoExtensao, extensaoFonte) == 0)
        nomeBase[tamanhoNome - tamanhoExtensao] = '\0';
    sprintf(nomeEntrada, "%s%s", nomeBase, extensaoFonte);
    sprintf(nomeSaida, "%s.mvs", nomeBase);

    yyin = fopen(nomeEntrada, "r");
    if (!yyin) {
        fprintf(stderr, "Programa fonte '%s' nao encontrado!\n", nomeEntrada);
        return EXIT_FAILURE;
    }
    /* "wb": a quebra de linha sai como "\n" tambem no Windows,
       igual aos arquivos .mvs de referencia */
    yyout = fopen(nomeSaida, "wb");
    if (!yyout) {
        fprintf(stderr, "Nao foi possivel criar o arquivo '%s'!\n", nomeSaida);
        return EXIT_FAILURE;
    }

    yyparse();

    fclose(yyin);
    fclose(yyout);
    printf("Programa ok! Codigo gerado em '%s'.\n", nomeSaida);
    return EXIT_SUCCESS;
}
