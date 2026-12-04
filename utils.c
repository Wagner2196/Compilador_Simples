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
 * Estruturas de apoio do compilador:
 *   1. tratamento de erros;
 *   2. tabela de simbolos (variaveis, parametros e funcoes);
 *   3. pilha semantica (rotulos, tipos e contadores);
 *   4. verificacoes semanticas e rotinas auxiliares de geracao de codigo.
 *
 * Este arquivo nao e compilado sozinho: ele e incluido em sintatico.y
 * (#include "utils.c") depois de lexico.c, por isso enxerga yytext,
 * yyout, numeroLinha e TAMANHO_ATOMO.
 */

#include <stdarg.h>

#define TAMANHO_TABELA 100
#define TAMANHO_PILHA 100
#define MAXIMO_PARAMETROS 20

/*--------------------------------------------------------------
 * 1. Tratamento de erros
 *--------------------------------------------------------------*/

/*
 * Mostra a mensagem (no estilo do printf) com o numero da linha e
 * encerra a compilacao. O arquivo .mvs nao e apagado: ele fica com o
 * codigo gerado ate o ponto do erro, como nos testes do professor.
 */
void erro(const char *formato, ...) {
    va_list argumentos;

    fprintf(stderr, "ERRO na linha %d: ", numeroLinha);
    va_start(argumentos, formato);
    vfprintf(stderr, formato, argumentos);
    va_end(argumentos);
    fprintf(stderr, "\n");
    exit(EXIT_FAILURE);
}

/* Chamada pelo bison quando a entrada nao segue a gramatica. A mensagem
   padrao do bison ("syntax error") e trocada por uma em portugues. */
void yyerror(const char *mensagem) {
    (void) mensagem;  /* parametro exigido pelo bison, mas nao utilizado */
    if (yytext[0] == '\0')
        erro("erro sintatico: fim de arquivo inesperado");
    erro("erro sintatico proximo de '%s'", yytext);
}

/*--------------------------------------------------------------
 * 2. Tabela de simbolos
 *--------------------------------------------------------------*/

enum tipos { INTEIRO, LOGICO };
enum categorias { VARIAVEL, PARAMETRO, FUNCAO };
enum escopos { GLOBAL, LOCAL };

struct elementoTabelaSimbolos {
    char identificador[TAMANHO_ATOMO];
    int categoria;      /* VARIAVEL, PARAMETRO ou FUNCAO */
    int escopo;         /* GLOBAL ou LOCAL */
    int tipo;           /* INTEIRO ou LOGICO (na funcao, o tipo do retorno) */
    int endereco;       /* deslocamento na memoria da MVS (variaveis e parametros) */
    int rotulo;         /* rotulo do inicio do codigo (somente funcoes) */
    int numeroParametros;                    /* somente funcoes */
    int tiposParametros[MAXIMO_PARAMETROS];  /* somente funcoes */
};

struct elementoTabelaSimbolos tabelaSimbolos[TAMANHO_TABELA];
int posicaoTabela = 0;     /* primeira posicao livre da tabela */
int escopoAtual = GLOBAL;
int funcaoAtual = -1;      /* posicao da funcao em compilacao (-1 = programa principal) */

const char *nomeTipo(int tipo) {
    return tipo == INTEIRO ? "inteiro" : "logico";
}

/* A busca vai do fim para o inicio da tabela: os simbolos locais,
   inseridos por ultimo, escondem os globais de mesmo nome. */
int buscaSimbolo(const char *identificador) {
    int posicao;

    for (posicao = posicaoTabela - 1; posicao >= 0; posicao--)
        if (strcmp(tabelaSimbolos[posicao].identificador, identificador) == 0)
            return posicao;
    return -1;
}

/* Insere o simbolo no escopo atual e devolve a sua posicao na tabela.
   O escopo local comeca logo depois da funcao que esta sendo compilada. */
int insereSimbolo(const char *identificador, int categoria, int tipo, int endereco) {
    int inicioEscopo = (escopoAtual == GLOBAL) ? 0 : funcaoAtual + 1;
    int posicao;
    struct elementoTabelaSimbolos *elemento;

    for (posicao = inicioEscopo; posicao < posicaoTabela; posicao++)
        if (strcmp(tabelaSimbolos[posicao].identificador, identificador) == 0)
            erro("identificador '%s' declarado mais de uma vez", identificador);
    if (posicaoTabela == TAMANHO_TABELA)
        erro("tabela de simbolos cheia");

    elemento = &tabelaSimbolos[posicaoTabela];
    strcpy(elemento->identificador, identificador);
    elemento->categoria = categoria;
    elemento->escopo = escopoAtual;
    elemento->tipo = tipo;
    elemento->endereco = endereco;
    elemento->rotulo = 0;
    elemento->numeroParametros = 0;
    return posicaoTabela++;
}

/* Variavel ou parametro usado em expressao, atribuicao ou leitura. */
int buscaVariavel(const char *identificador) {
    int posicao = buscaSimbolo(identificador);

    if (posicao == -1)
        erro("variavel '%s' nao declarada", identificador);
    if (tabelaSimbolos[posicao].categoria == FUNCAO)
        erro("'%s' e uma funcao: na chamada, o '(' deve vir logo apos o nome", identificador);
    return posicao;
}

/* Nome seguido de '(' em uma expressao: precisa ser uma funcao declarada. */
int buscaFuncao(const char *identificador) {
    int posicao = buscaSimbolo(identificador);

    if (posicao == -1)
        erro("funcao '%s' nao declarada", identificador);
    if (tabelaSimbolos[posicao].categoria != FUNCAO)
        erro("'%s' nao e uma funcao", identificador);
    return posicao;
}

/* A funcao entra na tabela (escopo global) antes de o corpo ser
   compilado, o que permite chamadas recursivas. Em seguida, parametros
   e variaveis locais passam a ser inseridos no escopo local. */
void iniciaFuncao(const char *identificador, int tipo, int rotulo) {
    funcaoAtual = insereSimbolo(identificador, FUNCAO, tipo, 0);
    tabelaSimbolos[funcaoAtual].rotulo = rotulo;
    escopoAtual = LOCAL;
}

/* Enquanto a lista de parametros e lida, o campo endereco guarda apenas
   a ordem do parametro; o endereco real e calculado por
   ajustaEnderecosParametros, quando o total de parametros e conhecido. */
void insereParametro(const char *identificador, int tipo) {
    struct elementoTabelaSimbolos *funcao = &tabelaSimbolos[funcaoAtual];

    if (funcao->numeroParametros == MAXIMO_PARAMETROS)
        erro("funcao '%s' excede o limite de %d parametros",
             funcao->identificador, MAXIMO_PARAMETROS);
    insereSimbolo(identificador, PARAMETRO, tipo, funcao->numeroParametros);
    funcao->tiposParametros[funcao->numeroParametros] = tipo;
    funcao->numeroParametros++;
}

/*
 * Registro de ativacao de uma funcao com N parametros, com enderecos
 * relativos ao registrador de base D (definido pela instrucao ENSP):
 *
 *     D - (N + 3)   valor de retorno       (AMEM 1 feito por quem chama)
 *     D - (N + 2)   1o parametro
 *       ...
 *     D - 3         ultimo parametro
 *     D - 2         endereco de retorno    (SVCP)
 *     D - 1         valor anterior de D    (ENSP)
 *     D + 0 ...     variaveis locais       (AMEM feito pela funcao)
 */
void ajustaEnderecosParametros(void) {
    int numeroParametros = tabelaSimbolos[funcaoAtual].numeroParametros;
    int ordem;

    /* os parametros ocupam as posicoes da tabela logo apos a funcao */
    for (ordem = 0; ordem < numeroParametros; ordem++)
        tabelaSimbolos[funcaoAtual + 1 + ordem].endereco = ordem - numeroParametros - 2;
}

int enderecoValorRetorno(void) {
    return -(tabelaSimbolos[funcaoAtual].numeroParametros + 3);
}

/* No fim da funcao, seus parametros e variaveis locais saem da tabela;
   so o simbolo da propria funcao continua visivel para o restante do programa. */
void finalizaFuncao(void) {
    posicaoTabela = funcaoAtual + 1;
    funcaoAtual = -1;
    escopoAtual = GLOBAL;
}

/*--------------------------------------------------------------
 * 3. Pilha semantica
 *--------------------------------------------------------------*/

int pilhaSemantica[TAMANHO_PILHA];
int topoPilha = -1;

void empilha(int valor) {
    if (topoPilha == TAMANHO_PILHA - 1)
        erro("pilha semantica cheia");
    pilhaSemantica[++topoPilha] = valor;
}

int desempilha(void) {
    if (topoPilha == -1)
        erro("pilha semantica vazia");
    return pilhaSemantica[topoPilha--];
}

/*--------------------------------------------------------------
 * 4. Verificacoes semanticas e geracao de codigo
 *--------------------------------------------------------------*/

/* Operador binario: os dois operandos (no topo da pilha) devem ser do
   tipo tipoOperandos; o tipo do resultado fica no lugar deles. */
void testaTipo(int tipoOperandos, int tipoResultado) {
    int tipoDireita = desempilha();
    int tipoEsquerda = desempilha();

    if (tipoEsquerda != tipoOperandos || tipoDireita != tipoOperandos)
        erro("incompatibilidade de tipos: o operador exige operandos do tipo %s",
             nomeTipo(tipoOperandos));
    empilha(tipoResultado);
}

/* Condicao do se/enquanto e operando do nao precisam ser do tipo logico. */
void desempilhaTipoLogico(const char *contexto) {
    if (desempilha() != LOGICO)
        erro("incompatibilidade de tipos: %s deve ser do tipo logico", contexto);
}

/* Confere o argumento de numero "ordem" (contado a partir de 0) com o
   parametro correspondente da funcao chamada. */
void verificaArgumento(int posicaoFuncao, int ordem, int tipoArgumento) {
    struct elementoTabelaSimbolos *funcao = &tabelaSimbolos[posicaoFuncao];

    if (ordem >= funcao->numeroParametros)
        erro("excesso de argumentos na chamada de '%s': esperado(s) %d",
             funcao->identificador, funcao->numeroParametros);
    if (tipoArgumento != funcao->tiposParametros[ordem])
        erro("incompatibilidade de tipos no %do argumento de '%s': esperado %s, encontrado %s",
             ordem + 1, funcao->identificador,
             nomeTipo(funcao->tiposParametros[ordem]), nomeTipo(tipoArgumento));
}

void verificaQuantidadeArgumentos(int posicaoFuncao, int quantidadeArgumentos) {
    struct elementoTabelaSimbolos *funcao = &tabelaSimbolos[posicaoFuncao];

    if (quantidadeArgumentos != funcao->numeroParametros)
        erro("numero de argumentos incompativel na chamada de '%s': esperado(s) %d, encontrado(s) %d",
             funcao->identificador, funcao->numeroParametros, quantidadeArgumentos);
}

/* Variaveis globais usam enderecamento absoluto (CRVG/ARZG); parametros
   e variaveis locais usam enderecos relativos a D (CRVL/ARZL). */
void geraCarregaValor(int posicao) {
    if (tabelaSimbolos[posicao].escopo == GLOBAL)
        fprintf(yyout, "\tCRVG\t%d\n", tabelaSimbolos[posicao].endereco);
    else
        fprintf(yyout, "\tCRVL\t%d\n", tabelaSimbolos[posicao].endereco);
}

void geraArmazenaValor(int posicao) {
    if (tabelaSimbolos[posicao].escopo == GLOBAL)
        fprintf(yyout, "\tARZG\t%d\n", tabelaSimbolos[posicao].endereco);
    else
        fprintf(yyout, "\tARZL\t%d\n", tabelaSimbolos[posicao].endereco);
}
