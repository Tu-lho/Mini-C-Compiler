/*
 * main.cpp - Mini-C Compiler Driver
 * Integrates Flex (lexer) + Bison (parser) + LLVM (codegen)
 * AI Tool used: Claude (Anthropic)
 *
 * Usage: minic <source.c> [-o output] [--emit-ir] [--dump-ast]
 */

#include <iostream>
#include <string>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <unistd.h>

#include "ast.h"
#include "codegen.h"

// Bison/Flex interface
extern FILE *yyin;
extern int   yyparse();
extern ProgramNode *ast_root;

static void usage(const char *prog) {
    fprintf(stderr,
        "Usage: %s <source.c> [-o output] [--emit-ir] [--dump-ast]\n"
        "  -o <file>    Output executable name (default: a.out)\n"
        "  --emit-ir    Print LLVM IR to stdout instead of compiling\n"
        "  --dump-ast   Print AST to stdout\n",
        prog);
    exit(1);
}

int main(int argc, char *argv[]) {
    if (argc < 2) usage(argv[0]);

    const char *inputFile = nullptr;
    std::string outputFile = "a.out";
    bool emitIR   = false;
    bool dumpAST  = false;

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-o") == 0) {
            if (i + 1 >= argc) usage(argv[0]);
            outputFile = argv[++i];
        } else if (strcmp(argv[i], "--emit-ir") == 0) {
            emitIR = true;
        } else if (strcmp(argv[i], "--dump-ast") == 0) {
            dumpAST = true;
        } else if (argv[i][0] != '-') {
            inputFile = argv[i];
        } else {
            usage(argv[0]);
        }
    }

    if (!inputFile) usage(argv[0]);

    // Open source file
    yyin = fopen(inputFile, "r");
    if (!yyin) {
        perror(inputFile);
        return 1;
    }

    // Parse (Flex + Bison)
    if (yyparse() != 0) {
        fclose(yyin);
        return 1;
    }
    fclose(yyin);

    if (!ast_root) {
        fprintf(stderr, "Error: empty parse result\n");
        return 1;
    }

    // Optional AST dump
    if (dumpAST) {
        ast_root->dump();
        return 0;
    }

    // LLVM Code Generation
    CodeGen cg(inputFile);
    try {
        cg.generate(ast_root);
    } catch (const std::exception &e) {
        fprintf(stderr, "Codegen error: %s\n", e.what());
        return 1;
    }

    if (emitIR) {
        cg.emitIR();
        return 0;
    }

    // Emit IR to temp file
    std::string irFile  = std::string(inputFile) + ".ll";
    std::string objFile = std::string(inputFile) + ".o";

    cg.emitIR(irFile);

    // Compile IR → object file using clang
    std::string clangCmd = "clang -O2 -c " + irFile + " -o " + objFile;
    if (system(clangCmd.c_str()) != 0) {
        fprintf(stderr, "clang compilation failed\n");
        return 1;
    }

    // Link → executable
    std::string linkCmd = "clang " + objFile + " -o " + outputFile + " -lm";
    if (system(linkCmd.c_str()) != 0) {
        fprintf(stderr, "Linking failed\n");
        return 1;
    }

    // Clean up temp files
    remove(irFile.c_str());
    remove(objFile.c_str());

    printf("Compiled: %s → %s\n", inputFile, outputFile.c_str());
    return 0;
}
