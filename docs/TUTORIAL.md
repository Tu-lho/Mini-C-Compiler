# Mini-C Compiler — Tutorial Completo

> **AI LLM utilizado:** Claude (Anthropic — claude-sonnet-4-6)  
> **Prompts em inglês** conforme recomendação do professor.  
> Principais prompts usados:
> - *"Generate a Flex lexer for a Mini-C language supporting int, bool, float types, if/else, while, for, functions, I/O, and command-line args"*
> - *"Generate a Bison parser for Mini-C with full AST, supporting declarations, control flow, functions, I/O and LLVM codegen hooks"*
> - *"Design a clean AST class hierarchy for Mini-C compatible with LLVM C++ API codegen, visitor pattern"*
> - *"Generate LLVM C++ API codegen for a Mini-C AST with scoped symbol table, printf, argc/argv, and standard control flow"*

---

## 1. Estrutura do Projeto

```
mini-c-compiler/
├── Makefile
├── README.md
├── src/
│   ├── lexer.l        ← Analisador Léxico (Flex)
│   ├── parser.y       ← Gramática + Ações Semânticas (Bison)
│   ├── ast.h          ← Definições dos nós AST
│   ├── ast.cpp        ← Implementação do dump AST
│   ├── symtable.h     ← Tabela de Símbolos com Escopos
│   ├── codegen.h      ← Interface de Geração de Código LLVM
│   ├── codegen.cpp    ← Implementação da Geração LLVM IR
│   └── main.cpp       ← Driver principal do compilador
├── tests/
│   ├── factor.c       ← Fatoração de inteiros
│   ├── isprime.c      ← Verificação de primo
│   ├── fibonacci.c    ← Sequência de Fibonacci
│   └── pidigits.c     ← Dígitos de Pi
└── scripts/
    └── run_tests.sh   ← Script de teste automatizado
```

---

## 2. Configuração do Ambiente

### Instalação das dependências

```bash
sudo apt update
sudo apt install -y flex bison clang llvm-dev build-essential
```

### Verificação do ambiente

```bash
gcc -v
flex --version
bison --version
nasm -v
clang --version
llvm-config --version
```

![Versoes das dependencias](evidence/print_versoes.png)

---

## 3. Análise Léxica — `lexer.l`

O Flex transforma o código-fonte Mini-C em um fluxo de **tokens**. Cada token é reconhecido por uma **expressão regular** (autômato finito determinístico — AFD):

### Tokens definidos

| Categoria       | Exemplos                          | Regex no Flex             |
|----------------|-----------------------------------|---------------------------|
| Keywords        | `int`, `if`, `while`, `return`    | `"int"` → retorna `TOK_INT` |
| Identificadores | `x`, `main`, `result`            | `[a-zA-Z_][a-zA-Z0-9_]*` |
| Inteiros        | `42`, `0`, `1000`                | `[0-9]+`                  |
| Floats          | `3.14`, `0.5`                    | `[0-9]+\.[0-9]+`          |
| Strings         | `"hello"`, `"%d\n"`              | `\"([^\"\\]|\\.)*\"`      |
| Operadores      | `+`, `-`, `==`, `&&`             | literais                  |
| Comentários     | `// ...`, `/* ... */`            | descartados               |

### Autômatos Finitos (AFD)

O Flex converte cada regra em AFDs internamente e os combina em um único DFA mínimo. Para verificar:

```bash
# Gera o arquivo de análise léxica
flex -o build/lexer.yy.cpp src/lexer.l
# Para ver os estados do AFD gerado:
flex --verbose src/lexer.l
```

---

## 4. Análise Sintática — `parser.y`

O Bison implementa um **parser LALR(1)** — autômato de pilha determinístico com 1 token de lookahead.

### Gramática (CFG — Context Free Grammar) do Mini-C

```
program       → decl_list
decl_list     → decl_list decl | decl
decl          → func_decl | var_decl
type_spec     → int | bool | float | void | char | type_spec *
var_decl      → type_spec ID ; | type_spec ID = expr ; | type_spec ID [ INT_LIT ] ;
func_decl     → type_spec ID ( param_list ) block
param_list    → param_list , type_spec ID | type_spec ID
              | int argc , char * * argv      /* literal main(argc, argv) special case */
              | ε
block         → { stmt_list } | { }
stmt          → var_decl | if_stmt | while_stmt | for_stmt
              | return_stmt | block | expr_stmt | printf_stmt
if_stmt       → if ( expr ) stmt | if ( expr ) stmt else stmt
while_stmt    → while ( expr ) stmt
for_stmt      → for ( for_init expr ; for_update ) stmt
return_stmt   → return expr ; | return ;
expr          → expr + expr | expr - expr | expr * expr
              | expr / expr | expr % expr
              | expr == expr | expr != expr
              | expr < expr | expr <= expr
              | expr > expr | expr >= expr
              | expr && expr | expr || expr
              | ! expr | - expr
              | ID = expr | ID++ | ID-- | ++ID | --ID
              | ID [ expr ] = expr | ID [ expr ]
              | ID ( arg_list )
              | atoi ( expr ) | argv [ expr ] | argc
              | INT_LIT | FLOAT_LIT | true | false
              | STRING_LIT | ID | ( expr )
```

> **Nota sobre `argc`/`argv`:** como são palavras reservadas do léxico (usadas como
> keywords embutidas em qualquer função), elas não podem aparecer como nomes de
> parâmetro via a regra genérica `param_list`. Por isso a assinatura literal
> `int main(int argc, char **argv)` tem uma alternativa de gramática dedicada,
> que reconhece a sequência exata de tokens e gera os mesmos `ParamNode`s — o
> `CodeGen`, ao gerar código para `main`, ignora a lista de parâmetros do AST
> e amarra `argc`/`argv` diretamente aos argumentos da função LLVM.

### Verificar gramática

```bash
bison -d -v -o build/parser.tab.cpp src/parser.y
# Gera parser.output com os estados LALR(1)
cat build/parser.output | head -100
```

---

## 5. AST — Abstract Syntax Tree

O parser constrói uma árvore de nós C++ herdados de `ASTNode`. Exemplos de nós:

```
ProgramNode
└── FuncDeclNode (main)
    └── BlockNode
        ├── VarDeclNode (int n)
        ├── AssignNode  (n = atoi(argv[1]))
        ├── WhileNode
        │   ├── BinOpNode (<=)
        │   └── BlockNode
        │       └── PrintfNode
        └── ReturnNode (0)
```

Para visualizar a AST de um programa:

```bash
./minic tests/factor.c --dump-ast
```

---

## 6. Tabela de Símbolos — `symtable.h`

Implementada como **pilha de escopos** (stack of hash maps):

- `pushScope()` — entra em novo bloco `{}`
- `popScope()` — sai do bloco
- `declare(name, symbol)` — declara variável no escopo atual
- `lookup(name)` — busca subindo os escopos (variável mais local vence)

Detecta: redeclaração, uso de variável não declarada, tipo errado.

---

## 7. Geração de Código LLVM IR — `codegen.cpp`

### Fluxo de compilação

```
source.c → Flex → tokens → Bison → AST → CodeGen → LLVM IR (.ll)
                                                         ↓
                                               clang -O2 → .o → executável
```

### Tipos LLVM mapeados

| Mini-C  | LLVM IR Type    |
|---------|-----------------|
| `int`   | `i32`           |
| `bool`  | `i1`            |
| `float` | `float`         |
| `void`  | `void`          |
| string  | `i8*` (global)  |

### Estrutura de `main` com argc/argv

A função `main` é gerada com assinatura `i32 @main(i32 %argc, ptr %argv)`. Como `argc`/`argv`
são palavras reservadas do léxico, o parser reconhece a sequência literal de tokens
`int argc, char **argv` como um caso especial na lista de parâmetros — o `CodeGen` ignora
os parâmetros declarados em `main` e amarra `argc`/`argv` diretamente aos argumentos LLVM
da função. Em LLVM 16+ ponteiros são opacos (`ptr` em vez de `i8**`/`i32*`), então o tipo
aparece apenas como `ptr` no IR.

### Verificar o IR gerado

```bash
./minic tests/factor.c --emit-ir
```

Saída real (trecho, gerada pelo compilador deste projeto):
```llvm
define i32 @main(i32 %argc, ptr %argv) {
entry:
  %n = alloca i32, align 4
  store i32 0, ptr %n, align 4
  %argvptr = getelementptr ptr, ptr %argv, i32 1
  %argvload = load ptr, ptr %argvptr, align 8
  %atoitmp = call i32 @atoi(ptr %argvload)
  store i32 %atoitmp, ptr %n, align 4
  ...
}
```

---

## 8. Compilando e Executando os Programas de Teste

### Build do compilador

```bash
make
```

### Compilar e executar cada programa

#### factor — Fatoração em Primos

```bash
./minic tests/factor.c -o factor
./factor 84       # → 2 2 3 7
./factor 100      # → 2 2 5 5
./factor 13       # → 13
```

#### isprime — Verificação de Primo

```bash
./minic tests/isprime.c -o isprime
./isprime 17      # → true
./isprime 100     # → false
./isprime 2       # → true
```

#### fibonacci — Número de Fibonacci

```bash
./minic tests/fibonacci.c -o fibonacci
./fibonacci 10    # → 55
./fibonacci 20    # → 6765
./fibonacci 1     # → 1
```

#### pidigits — Dígitos de Pi

```bash
./minic tests/pidigits.c -o pidigits
./pidigits 5      # → 31415
./pidigits 10     # → 3141592653
```

### Rodar todos os testes de uma vez

```bash
make test
```

---

## 9. Problemas Comuns e Debug

### Erro: `llvm-config not found`

```bash
sudo apt install llvm-dev
# Se tiver versão específica:
sudo apt install llvm-14-dev
```

### Erro: `undefined reference to llvm::...`

O Makefile detecta automaticamente a versão. Se falhar:

```bash
export LLVM_CONFIG=llvm-config-14   # ajuste a versão
make
```

### Erro léxico: `unexpected character`

O lexer rejeita o caractere. Verifique: o Mini-C **não suporta** `#include`, `#define`,
ponteiros genéricos (`*ptr`), nem arrays de tamanho dinâmico (o tamanho do array tem
que ser um literal inteiro, ex. `int a[100];`).

### Erro de parse em `main(int argc, char **argv)`

`argc` e `argv` são **palavras reservadas** do léxico (viram tokens `TOK_ARGC`/`TOK_ARGV`,
não `TOK_ID`), então não podem ser usadas como nome de variável/parâmetro em nenhum outro
lugar do programa. A gramática só aceita esses dois identificadores juntos, na lista de
parâmetros, exatamente na forma `int argc, char **argv` (caso especial só para `main`).

### Erro semântico: `Redeclaration of 'x'`

Variável declarada duas vezes no mesmo escopo. Mova para escopo diferente ou remova a duplicata.

### Ver o IR gerado antes de compilar

```bash
./minic tests/factor.c --emit-ir > factor.ll
cat factor.ll
# Validar com LLVM:
opt --verify factor.ll
```

### Ver a AST

```bash
./minic tests/isprime.c --dump-ast
```

### Erro no Bison: `shift/reduce conflict`

Verifique precedência de operadores no `parser.y`. O Mini-C usa `%prec` para resolver ambiguidade `if-else`.

---

## 10. Arquivos de Saída para Entrega

Após compilar com sucesso, rodamos a bateria de testes automatizada para garantir que todos os algoritmos funcionam:

```bash
make test
```

![Bateria de Testes Passando](evidence/print_make_test.png)

Em seguida, podemos compilar e executar manualmente um de nossos programas, como o algoritmo de extração de dígitos de Pi:

```bash
./minic tests/pidigits.c -o pidigits
./pidigits 5
```

![Execução do PiDigits](evidence/print_pidigits.png)

Também podemos visualizar o Intermediate Representation (IR) gerado pelo LLVM antes da compilação final:

```bash
./minic tests/factor.c --emit-ir
```
Código LLVM IR Gerado:

![Código LLVM IR Gerado](evidence/print_emit1.png)
![Código LLVM IR Gerado](evidence/print_emit2.png)
![Código LLVM IR Gerado](evidence/print_emit3.png)

Para gerar os restantes arquivos exigidos para a entrega, utilizamos os seguintes comandos:

```bash
# Salvar o arquivo .ll (IR):
./minic tests/factor.c --emit-ir > tests/factor.ll

# Bison output (gramática/estados):
bison -d -v -o /dev/null src/parser.y
mv parser.output tests/

# Flex output:
flex --verbose src/lexer.l 2>&1 | tee tests/lexer_stats.txt
```
