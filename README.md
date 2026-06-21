# Mini-C Compiler

> Toy compiler for the **Mini-C** language built with **Flex**, **Bison**, and **LLVM C++ API**.  
> Developed for the Compilers course — University project.

---

## ⚙️ Status

Build verified from a clean checkout on Ubuntu 24.04 with `flex 2.6.4`, `bison 3.8.2`,
`clang/llvm 18.1.3`. `make && make test` → **14/14 tests passing**. See `evidence/` for the
full build log, generated `.ll`/`.s` files, Bison's LALR state report, and a test-run
transcript.

### Changelog (fixes applied after the first draft)

| Area | Issue | Fix |
|---|---|---|
| `parser.y` | `TOK_TRUE`/`TOK_FALSE` declared twice | removed duplicate `%token` line |
| `parser.y` | missing `%type` for `printf_stmt`, `for_init`, `for_update` | added declarations |
| `parser.y` | `%union` types (`ASTNode`, `TypeKind`, …) not visible to the generated header | added `%code requires { #include "ast.h" }` |
| `lexer.l` | comments at column 0 inside the rules section were parsed as malformed rules by Flex | indented all in-rules comments |
| `Makefile` | Bison 3.8 emits `parser.tab.hpp` for a `.cpp` output, but the lexer expected `parser.tab.h` | pinned the header name with `--defines=` |
| `Makefile` | `llvm-config --cxxflags` injects `-fno-exceptions`, but the code uses `throw`/`try/catch` | appended `-fexceptions` after the LLVM flags |
| `codegen.cpp` | used LLVM APIs removed since opaque pointers became mandatory (`getInt8PtrTy`, `Function::getBasicBlockList()`) | ported to `PointerType::get(ctx, 0)` / `BasicBlock::insertInto()` (LLVM 16+ compatible) |
| `parser.y` / lexer | `argc`/`argv` are reserved keywords, so the literal C signature `main(int argc, char **argv)` used by all 4 required test programs could never parse as plain identifiers | added a dedicated grammar alternative recognizing that literal token sequence for `main`'s parameter list (CodeGen already binds argc/argv from the LLVM function args directly and ignores the parsed param list for `main`) |
| language | no array type at all | added `type ID[N];` declaration and `ID[expr]` read/write (AST: `ArrayDeclNode`/`ArrayRefNode`/`ArrayAssignNode`; codegen via `GEP` into an `alloca`'d `ArrayType`) |
| `tests/pidigits.c` | didn't compute π — printed a hardcoded digit array, and used array syntax the language didn't support yet | rewritten with the actual unbounded spigot algorithm (Rabinowitz & Wagon), using the new array support |
| `tests/factor.c` | trailing space in output for perfect-power inputs (e.g. `factor 100` → `"2 2 5 5 "`) | fixed separator logic |

---

## Team Members

| Name |
|------|
| João Gabriel Guedes Vianna |
| Matheus Giampaoli Silva |
| Túlio Gonçalves Vieira |

---

## AI Tools Used

| Tool | Purpose | Prompts language |
|------|---------|-----------------|
| Claude (Anthropic — claude-sonnet-4-6) | Code generation, debugging, review, documentation | English |

**Key prompts used:**
- *"Generate a Flex lexer for a Mini-C language supporting int, bool, float types, if/else, while, for, functions, I/O, and command-line args"*
- *"Generate a Bison parser for Mini-C with full AST, supporting declarations, control flow, functions, I/O and LLVM codegen hooks"*
- *"Design a clean AST class hierarchy for Mini-C compatible with LLVM C++ API codegen, visitor pattern"*
- *"Generate LLVM C++ API codegen for a Mini-C AST with scoped symbol table, printf, argc/argv, and standard control flow"*
- *"Diagnose and fix Flex/Bison/LLVM build errors against LLVM 18 (opaque pointers), and add array-type support to the AST/parser/codegen"*

---

## Language: Mini-C

A minimal subset of the C language supporting:

- **Types:** `int`, `bool`, `float`, `void`, `char` (only meaningful as `char*`/`char**`, for the literal `main` signature)
- **Variables:** declaration and assignment
- **Arrays:** fixed-size, e.g. `int a[100];`, read/write via `a[i]`
- **Control flow:** `if/else`, `while`, `for`
- **Functions:** with parameters and return values
- **I/O:** `printf` with format strings
- **CLI args:** `argc`, `argv[i]`, `atoi(...)` as built-in keywords; the literal C signature
  `int main(int argc, char **argv)` is special-cased in the grammar since `argc`/`argv`
  are reserved words
- **Operators:** arithmetic, logical, relational, increment/decrement
- **Comments:** `//` line comments, `/* */` block comments

---

## Project Structure

```
mini-c-compiler/
├── Makefile
├── README.md
├── src/
│   ├── lexer.l        ← Flex lexical analyzer
│   ├── parser.y       ← Bison grammar + semantic actions
│   ├── ast.h / ast.cpp        ← AST nodes
│   ├── symtable.h             ← Scoped symbol table
│   ├── codegen.h / codegen.cpp ← LLVM C++ API code generation
│   └── main.cpp               ← Compiler driver
├── tests/
│   ├── factor.c       ← Prime factorization
│   ├── isprime.c      ← Prime check
│   ├── fibonacci.c    ← Fibonacci number
│   └── pidigits.c     ← Pi digits
├── scripts/
│   └── run_tests.sh   ← Automated test runner
└── docs/
    └── TUTORIAL.md    ← Complete step-by-step tutorial
```

---

## Build & Run

### Requirements

```bash
sudo apt install flex bison llvm-dev clang build-essential
```

### Environment check

```bash
gcc -v && flex --version && bison --version && clang --version && llvm-config --version
```

### Build the compiler

```bash
make
```

### Compile a Mini-C program

```bash
./minic tests/factor.c -o factor
./factor 84          # → 2 2 3 7
```

### Run all tests

```bash
make test
```

### Options

```bash
./minic <source.c> -o <output>   # Compile to executable
./minic <source.c> --emit-ir     # Print LLVM IR
./minic <source.c> --dump-ast    # Print AST
```

---

## Test Programs

| Program | Input | Expected Output |
|---------|-------|----------------|
| `factor.c`   | `84`  | `2 2 3 7`         |
| `factor.c`   | `100` | `2 2 5 5`         |
| `isprime.c`  | `17`  | `true`            |
| `isprime.c`  | `100` | `false`           |
| `fibonacci.c`| `10`  | `55`              |
| `fibonacci.c`| `20`  | `6765`            |
| `pidigits.c` | `5`   | `31415`           |
| `pidigits.c` | `10`  | `3141592653`      |

---

## Compilation Pipeline

```
source.c
   ↓ Flex (lexer.l)
 Tokens
   ↓ Bison (parser.y)
   AST
   ↓ CodeGen (codegen.cpp)
 LLVM IR (.ll)
   ↓ clang -O2
  .o object
   ↓ clang (linker)
 executable
```

---

## References

- 🐉 Dragon Book — *Compilers: Principles, Techniques, and Tools*
- https://github.com/westes/flex
- https://www.gnu.org/software/bison/
- https://llvm.org/docs/
