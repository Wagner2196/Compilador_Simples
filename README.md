
# Compilador da Linguagem Simples

![Linguagem](https://img.shields.io/badge/Linguagem-C-00599C?logo=c)
![Flex](https://img.shields.io/badge/Analisador_Léxico-Flex-orange)
![Bison](https://img.shields.io/badge/Analisador_Sintático-Bison-green)
![Linux](https://img.shields.io/badge/Ambiente-Linux-FCC624?logo=linux&logoColor=black)
![Testes](https://img.shields.io/badge/Testes-24%2F24-brightgreen)
![Status](https://img.shields.io/badge/Status-Concluído-brightgreen)

## Sobre o projeto

Este projeto foi desenvolvido como trabalho acadêmico da disciplina de **Teoria de Linguagens e Compiladores**, do curso de Bacharelado em Ciência da Computação da Universidade Federal de Alfenas (UNIFAL-MG).

O trabalho consiste na implementação e extensão de um compilador para a linguagem Simples, utilizando como referência os materiais didáticos e códigos-base disponibilizados pelo Prof. Luiz Eduardo da Silva, autor do livro **Teoria de Linguagens e Compiladores**.

O compilador realiza análises léxica, sintática e semântica, traduzindo programas escritos na linguagem Simples em instruções executáveis pela Máquina Virtual Simples (MVS).

## Objetivos

O principal objetivo do projeto é implementar o suporte a funções semelhantes às encontradas na linguagem C, permitindo múltiplos pontos de saída por meio do comando `retorne`.

Os objetivos específicos incluem:

- Implementar a declaração e chamada de funções.
- Implementar a passagem de parâmetros por valor.
- Permitir múltiplos pontos de retorno.
- Implementar o controle de escopos.
- Validar os tipos e a quantidade de argumentos.
- Permitir chamadas aninhadas e recursivas.
- Gerenciar os registros de ativação das funções.
- Gerar código compatível com a Máquina Virtual Simples.
- Validar o funcionamento do compilador por meio de testes.

## Tecnologias utilizadas

| Tecnologia | Finalidade |
|---|---|
| C | Implementação do compilador |
| Flex | Geração do analisador léxico |
| GNU Bison | Geração do analisador sintático |
| GCC | Compilação do código C |
| GNU Make | Automatização da compilação |
| MVS | Execução do código gerado |
| Linux / WSL | Ambiente de desenvolvimento |
| Git | Controle de versão |
| GitHub | Hospedagem e desenvolvimento colaborativo |

## Arquitetura do compilador

```mermaid
flowchart TD
    A["Programa-fonte (.simples)"] --> B["Analisador Léxico - Flex"]
    B --> C["Analisador Sintático - Bison"]
    C <--> D["Análise Semântica"]
    D <--> E["Tabela de Símbolos"]
    D <--> F["Pilha Semântica"]
    C --> G["Geração de Código"]
    G --> H["Código Intermediário (.mvs)"]
    H --> I["Máquina Virtual Simples"]
    I --> J["Resultado da Execução"]
```

### Etapas da compilação

1. **Análise léxica:** identifica os elementos que compõem o código-fonte e os transforma em tokens.

2. **Análise sintática:** verifica se a sequência de tokens respeita as regras gramaticais da linguagem Simples.

3. **Análise semântica:** verifica a consistência das declarações, tipos, escopos, parâmetros e retornos.

4. **Geração de código:** traduz as construções da linguagem em instruções da Máquina Virtual Simples.

5. **Execução:** a MVS interpreta as instruções geradas e executa o programa.

A análise semântica e a geração de código são realizadas durante a análise sintática, por meio das ações associadas às regras gramaticais do Bison.

## Funcionalidades implementadas

### Análise léxica

- [x] Reconhecimento de palavras reservadas.
- [x] Reconhecimento de identificadores.
- [x] Reconhecimento de números inteiros.
- [x] Reconhecimento de operadores aritméticos.
- [x] Reconhecimento de operadores relacionais.
- [x] Reconhecimento de operadores lógicos.
- [x] Reconhecimento de nomes de funções.
- [x] Reconhecimento de comentários.
- [x] Identificação de símbolos inválidos.
- [x] Controle da numeração das linhas.
- [x] Tratamento de palavras reservadas seguidas de parênteses.

### Análise sintática

- [x] Reconhecimento da estrutura de programas.
- [x] Declaração de variáveis.
- [x] Declaração de funções.
- [x] Declaração de parâmetros.
- [x] Chamadas de funções.
- [x] Comandos de leitura e escrita.
- [x] Comandos de atribuição.
- [x] Estruturas condicionais.
- [x] Estruturas de repetição.
- [x] Expressões aritméticas, relacionais e lógicas.
- [x] Comando `retorne`.

### Análise semântica

- [x] Implementação da tabela de símbolos.
- [x] Implementação da pilha semântica.
- [x] Controle de escopos globais e locais.
- [x] Verificação de identificadores não declarados.
- [x] Verificação de declarações duplicadas.
- [x] Verificação de compatibilidade de tipos.
- [x] Validação da quantidade de argumentos.
- [x] Validação dos tipos dos argumentos.
- [x] Validação dos tipos de retorno.
- [x] Restrição do comando `retorne` ao interior das funções.
- [x] Verificação de caminhos que podem terminar sem retorno.

### Suporte a funções

- [x] Funções com retorno inteiro.
- [x] Funções com retorno lógico.
- [x] Funções com parâmetros.
- [x] Funções sem parâmetros.
- [x] Passagem de parâmetros por valor.
- [x] Múltiplos pontos de retorno.
- [x] Chamadas aninhadas.
- [x] Chamadas recursivas.
- [x] Variáveis locais.
- [x] Gerenciamento dos registros de ativação.

### Geração de código

- [x] Geração de instruções para a MVS.
- [x] Gerenciamento de variáveis globais e locais.
- [x] Gerenciamento dos endereços dos parâmetros.
- [x] Alocação e liberação de memória.
- [x] Geração de rótulos.
- [x] Geração de desvios condicionais e incondicionais.
- [x] Geração de chamadas e retornos de funções.
- [x] Geração de operações aritméticas e lógicas.

## Estrutura do projeto

```text
Compilador_Simples/
│
├── lexico.l
├── sintatico.y
├── utils.c
├── makefile
├── mvs.c
├── testes/
├── Documento/
├── .gitignore
└── README.md
```

### Descrição dos arquivos

| Arquivo | Descrição |
|---|---|
| `lexico.l` | Especificação do analisador léxico utilizando Flex. |
| `sintatico.y` | Gramática da linguagem, ações semânticas e geração de código utilizando Bison. |
| `utils.c` | Tabela de símbolos, pilha semântica, verificações e funções auxiliares. |
| `makefile` | Automatização do processo de compilação. |
| `mvs.c` | Código da máquina virtual disponibilizada para execução dos programas compilados. |
| `testes/` | Programas de teste e arquivos MVS de referência. |
| `Documento/` | Materiais de referência e documentação acadêmica. |
| `.gitignore` | Configuração dos arquivos ignorados pelo Git. |
| `README.md` | Documentação do projeto. |

## Funções implementadas

### Tratamento de erros

| Função | Responsabilidade |
|---|---|
| `erro()` | Exibe mensagens de erro e encerra a compilação. |
| `yyerror()` | Trata os erros sintáticos identificados pelo Bison. |

### Tabela de símbolos

| Função | Responsabilidade |
|---|---|
| `nomeTipo()` | Retorna a representação textual de um tipo. |
| `buscaSimbolo()` | Localiza um identificador na tabela de símbolos. |
| `insereSimbolo()` | Insere um símbolo na tabela. |
| `buscaVariavel()` | Localiza e valida variáveis e parâmetros. |
| `buscaFuncao()` | Localiza e valida funções declaradas. |
| `iniciaFuncao()` | Registra uma função e inicia seu escopo local. |
| `insereParametro()` | Registra os parâmetros de uma função. |
| `ajustaEnderecosParametros()` | Calcula os endereços dos parâmetros. |
| `enderecoValorRetorno()` | Calcula o endereço destinado ao valor de retorno. |
| `finalizaFuncao()` | Remove os símbolos locais e restaura o escopo global. |

### Pilha semântica

| Função | Responsabilidade |
|---|---|
| `empilha()` | Insere informações na pilha semântica. |
| `desempilha()` | Remove e retorna informações da pilha semântica. |

### Verificações semânticas

| Função | Responsabilidade |
|---|---|
| `testaTipo()` | Verifica a compatibilidade dos tipos dos operandos. |
| `desempilhaTipoLogico()` | Verifica se uma expressão possui tipo lógico. |
| `verificaArgumento()` | Valida o tipo e a posição de um argumento. |
| `verificaQuantidadeArgumentos()` | Valida a quantidade de argumentos de uma chamada. |

### Geração de código

| Função | Responsabilidade |
|---|---|
| `geraCarregaValor()` | Gera instruções para carregar valores da memória. |
| `geraArmazenaValor()` | Gera instruções para armazenar valores na memória. |

### Funções complementares

| Função | Arquivo | Responsabilidade |
|---|---|---|
| `copiaAtomo()` | `lexico.l` | Armazena o lexema reconhecido pelo analisador léxico. |
| `main()` | `sintatico.y` | Gerencia os arquivos e inicia o processo de compilação. |

Ao todo, o compilador possui 22 funções C escritas manualmente, sem considerar as funções geradas automaticamente pelo Flex e pelo Bison.

## Instalação e configuração

### Pré-requisitos

- Linux ou Windows com WSL.
- GCC.
- Flex.
- GNU Bison.
- GNU Make.
- Git.

### Instalação das dependências

Em ambientes Ubuntu ou Debian:

```bash
sudo apt update
sudo apt install gcc flex bison make git
```

### Clonando o repositório

```bash
git clone https://github.com/Wagner2196/Compilador_Simples.git
cd Compilador_Simples
```

## Compilação

Para compilar o projeto, execute:

```bash
make
```

O Makefile executa as seguintes etapas:

1. Geração do analisador léxico pelo Flex.
2. Geração do analisador sintático pelo Bison.
3. Compilação do código utilizando GCC.
4. Geração do executável `simples`.

### Limpeza dos arquivos gerados

```bash
make limpa
```

### Recompilação completa

```bash
make limpa
make
```

## Utilização

Para compilar um programa escrito na linguagem Simples, utilize:

```bash
./simples nomeprograma.simples
```

Também é possível informar o nome do programa sem a extensão:

```bash
./simples nomeprograma
```

O compilador gera um arquivo com extensão `.mvs`, contendo as instruções correspondentes ao programa-fonte.

### Compilando um programa de teste

Para preservar os arquivos MVS de referência, recomenda-se criar uma pasta de validação:

```bash
mkdir -p validacao
cp testes/*.simples validacao/
```

Em seguida:

```bash
./simples validacao/t1.simples
```

## Executando a Máquina Virtual Simples

Compile a máquina virtual:

```bash
gcc mvs.c -o mvs
```

Execute o código gerado pelo compilador:

```bash
./mvs validacao/t1.mvs
```

## Exemplos de utilização

### Exemplo 1 — Função com múltiplos retornos

```text
programa exemplo

fn inteiro maior(inteiro A inteiro B)
inicio
    se A > B
        entao retorne A
        senao retorne B
    fimse
fimfn

inicio
    escreva maior(10 20)
fimprograma
```

Saída esperada:

```text
Saida = 20
```

### Exemplo 2 — Função recursiva

```text
programa exemplo

fn inteiro fatorial(inteiro a)
inicio
    se a > 0
        entao retorne a * fatorial(a - 1)
        senao retorne 1
    fimse
fimfn

inicio
    escreva fatorial(5)
fimprograma
```

Saída esperada:

```text
Saida = 120
```

### Exemplo 3 — Chamadas aninhadas

```text
programa exemplo

fn inteiro quadrado(inteiro x)
inicio
    retorne x * x
fimfn

inicio
    escreva quadrado(quadrado(3))
fimprograma
```

Saída esperada:

```text
Saida = 81
```

### Exemplo 4 — Passagem de parâmetros por valor

```text
programa exemplo

inteiro x

fn inteiro incrementa(inteiro a)
inicio
    a <- a + 1
    retorne a
fimfn

inicio
    x <- 10
    escreva incrementa(x)
    escreva x
fimprograma
```

Saída esperada:

```text
Saida = 11
Saida = 10
```

O exemplo demonstra que a alteração realizada no parâmetro da função não modifica o valor da variável original.

## Instruções da Máquina Virtual Simples

Entre as principais instruções utilizadas pelo compilador estão:

| Instrução | Finalidade |
|---|---|
| `INPP` | Inicia o programa. |
| `FIMP` | Finaliza o programa. |
| `AMEM` | Aloca espaço na memória. |
| `DMEM` | Libera espaço na memória. |
| `CRCT` | Carrega uma constante. |
| `CRVG` | Carrega uma variável global. |
| `CRVL` | Carrega uma variável local ou parâmetro. |
| `ARZG` | Armazena um valor em uma variável global. |
| `ARZL` | Armazena um valor em um endereço local. |
| `SOMA` | Realiza uma soma. |
| `SUBT` | Realiza uma subtração. |
| `MULT` | Realiza uma multiplicação. |
| `DIVI` | Realiza uma divisão. |
| `DSVS` | Realiza um desvio incondicional. |
| `DSVF` | Realiza um desvio quando a condição é falsa. |
| `SVCP` | Salva o endereço de retorno da chamada. |
| `ENSP` | Estabelece o contexto de execução da função. |
| `RTSP` | Retorna da função. |
| `LEIA` | Realiza a leitura de um valor. |
| `ESCR` | Exibe um valor. |
| `NADA` | Representa uma instrução sem operação. |

## Testes e validação

O compilador foi submetido a 24 casos de teste, incluindo os testes oficiais disponibilizados pelo professor e testes adicionais desenvolvidos durante a implementação.

### Resultados

| Categoria | Aprovados | Total | Aproveitamento |
|---|---:|---:|---:|
| Testes oficiais | 12 | 12 | 100% |
| Testes adicionais | 12 | 12 | 100% |
| **Total** | **24** | **24** | **100%** |

### Testes oficiais

| Teste | Cenário avaliado | Resultado |
|---|---|---|
| T01 | Função com múltiplos retornos | Aprovado |
| T02 | Variáveis globais e locais | Aprovado |
| T03 | Chamadas aninhadas | Aprovado |
| T04 | Função recursiva | Aprovado |
| T05 | Composição de chamadas de funções | Aprovado |
| T06 | Função sem parâmetros | Aprovado |
| T07 | Parâmetros e retornos de diferentes tipos | Aprovado |
| T08 | Escopo de parâmetros e variáveis globais | Aprovado |
| T09 | Quantidade insuficiente de argumentos | Aprovado |
| T10 | Quantidade excessiva de argumentos | Aprovado |
| T11 | Incompatibilidade de tipos dos argumentos | Aprovado |
| T12 | Comando de retorno fora de uma função | Aprovado |

### Testes adicionais

| Teste | Cenário avaliado | Resultado |
|---|---|---|
| T13 | Tipo de retorno incompatível | Aprovado |
| T14 | Função não declarada | Aprovado |
| T15 | Declaração duplicada de função | Aprovado |
| T16 | Declaração duplicada de parâmetro | Aprovado |
| T17 | Variável fora do escopo | Aprovado |
| T18 | Espaço entre nome da função e parêntese na chamada | Aprovado |
| T18B | Espaço entre nome da função e parêntese na declaração | Aprovado |
| T19 | Função sem comando de retorno | Aprovado |
| T20 | Caminho condicional sem retorno | Aprovado |
| T21 | Utilização de variável como função | Aprovado |
| T22 | Passagem de parâmetros por valor | Aprovado |
| T23 | Palavra reservada seguida de parêntese | Aprovado |

Os testes envolvendo programas inválidos são considerados aprovados quando o compilador identifica e rejeita corretamente o erro esperado.

### Comparação com os resultados de referência

Os arquivos MVS gerados nos 12 testes oficiais foram comparados com os arquivos de referência fornecidos pelo professor.

A comparação foi realizada utilizando o comando:

```bash
diff -w testes/t1.mvs validacao/t1.mvs
```

Não foram identificadas diferenças nas comparações realizadas, desconsiderando diferenças de espaços em branco.

## Correções e melhorias

Durante o processo de desenvolvimento e validação, foram identificados e corrigidos dois problemas adicionais.

### Validação dos caminhos de retorno

Inicialmente, funções que não possuíam um comando de retorno ou apresentavam caminhos condicionais sem retorno poderiam ser aceitas pelo compilador.

Essa situação poderia comprometer o fluxo de execução na máquina virtual.

Para solucionar o problema, foi implementada uma verificação utilizando os valores semânticos das regras gramaticais do Bison.

A implementação permite identificar:

- Funções sem comando de retorno.
- Estruturas condicionais com caminhos sem retorno.
- Sequências de comandos que garantem um retorno.

A análise é conservadora e não realiza uma análise completa de todos os possíveis comportamentos em tempo de execução.

### Reconhecimento de palavras reservadas

Foi identificado um problema no analisador léxico relacionado ao reconhecimento de palavras reservadas seguidas imediatamente de parênteses.

Por exemplo:

```text
se(x > 5)
```

O analisador poderia interpretar incorretamente essa construção como um nome de função.

A solução utilizou o recurso de contexto posterior, denominado *trailing context*, disponibilizado pelo Flex.

Exemplo:

```lex
se/"("    return T_SE;
se        return T_SE;
```

Dessa forma, a palavra reservada é reconhecida corretamente, preservando o parêntese para a próxima etapa da análise léxica.

Após as correções, os testes oficiais e adicionais foram executados novamente, sem regressões identificadas.

## Limitações conhecidas

Por se tratar de um compilador desenvolvido para fins acadêmicos, a implementação possui algumas limitações:

- Tabela de símbolos com capacidade de 100 posições.
- Pilha semântica com capacidade de 100 posições.
- Limite de 20 parâmetros por função.
- Identificadores com até 99 caracteres.
- Necessidade de declaração prévia das funções, com suporte à autorrecursão.
- Análise conservadora dos caminhos de retorno.
- Limitações numéricas e de memória da máquina virtual utilizada.

Os resultados obtidos nos testes demonstram a conformidade com os cenários avaliados, mas não representam uma garantia de ausência de erros em todos os programas possíveis.

## Desenvolvedores

Projeto desenvolvido de forma colaborativa por:

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/Wagner2196">
        <img src="https://github.com/Wagner2196.png" width="120px;" alt="Wagner Donizete Gonçalves"/>
        <br />
        <b>Wagner Donizete Gonçalves</b>
      </a>
      <br />
      <sub>Desenvolvedor</sub>
    </td>
    <td align="center">
      <a href="https://github.com/Gabrielrzdev">
        <img src="https://github.com/Gabrielrzdev.png" width="120px;" alt="Gabriel Ramirez Cardoso Rodrigues"/>
        <br />
        <b>Gabriel Ramirez Cardoso Rodrigues</b>
      </a>
      <br />
      <sub>Desenvolvedor</sub>
    </td>
  </tr>
</table>

## Créditos e agradecimentos

Agradecemos ao Prof. Luiz Eduardo da Silva, responsável pela disciplina de Teoria de Linguagens e Compiladores, pelos conhecimentos compartilhados, materiais didáticos e códigos-base disponibilizados durante a disciplina.

Seu livro, **Teoria de Linguagens e Compiladores**, constituiu uma importante referência teórica e prática para o desenvolvimento deste projeto.

Os materiais e códigos-base fornecidos serviram de fundamento para a implementação, adaptação e extensão do compilador da linguagem Simples, contribuindo diretamente para a compreensão das etapas de compilação e geração de código.

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/luizedsilva">
        <img src="https://github.com/luizedsilva.png" width="120px;" alt="Prof. Luiz Eduardo da Silva"/>
        <br />
        <b>Prof. Luiz Eduardo da Silva</b>
      </a>
      <br />
      <sub>Professor e autor do material de referência</sub>
      <br />
      <sub>Universidade Federal de Alfenas</sub>
    </td>
  </tr>
</table>

## Referências

**SILVA, Luiz Eduardo da. Teoria de Linguagens e Compiladores.**

Material didático utilizado como referência para o desenvolvimento do projeto.

- [Livro — Teoria de Linguagens e Compiladores](https://luizedsilva.github.io/Livro-LTC/)
- [GitHub — Prof. Luiz Eduardo da Silva](https://github.com/luizedsilva)
- [Documentação oficial do Flex](https://westes.github.io/flex/manual/)
- [Documentação oficial do GNU Bison](https://www.gnu.org/software/bison/manual/)
- [Documentação oficial do GCC](https://gcc.gnu.org/onlinedocs/)
- [Documentação oficial do GNU Make](https://www.gnu.org/software/make/manual/)

## Informações acadêmicas

| Informação | Descrição |
|---|---|
| Instituição | Universidade Federal de Alfenas — UNIFAL-MG |
| Curso | Bacharelado em Ciência da Computação |
| Disciplina | Teoria de Linguagens e Compiladores |
| Professor | Luiz Eduardo da Silva |
| Projeto | Compilador da Linguagem Simples |
| Tema | Funções com parâmetros e múltiplos pontos de retorno |
| Ano | 2026 |

## Considerações finais

O desenvolvimento deste projeto permitiu aplicar conceitos fundamentais de teoria de linguagens e construção de compiladores, integrando análise léxica, análise sintática, análise semântica, gerenciamento de memória e geração de código.

A implementação do suporte a funções possibilitou compreender aspectos importantes relacionados ao controle de escopos, passagem de parâmetros, recursividade, registros de ativação e gerenciamento do fluxo de execução.

Os resultados obtidos durante a validação demonstraram o funcionamento das funcionalidades propostas nos casos de teste avaliados.

---

<p align="center">
  Desenvolvido por estudantes de Ciência da Computação da UNIFAL-MG.
</p>

<p align="center">
  Projeto acadêmico — Teoria de Linguagens e Compiladores — 2026.
</p>
