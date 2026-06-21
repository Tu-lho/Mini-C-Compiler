#pragma once
/*
 * codegen.h - LLVM Code Generation for Mini-C
 * AI Tool used: Claude (Anthropic) - Prompt: "Generate LLVM C++ API codegen for a Mini-C AST
 * with scoped symbol table, printf, argc/argv, and standard control flow"
 */

#include "ast.h"
#include "symtable.h"

#include <llvm/IR/IRBuilder.h>
#include <llvm/IR/LLVMContext.h>
#include <llvm/IR/Module.h>
#include <llvm/IR/Value.h>
#include <llvm/IR/Function.h>
#include <llvm/IR/Type.h>
#include <llvm/IR/Verifier.h>
#include <llvm/Support/raw_ostream.h>

#include <string>
#include <memory>

class CodeGen {
public:
    CodeGen(const std::string &moduleName);

    /* Entry point: generate IR for whole program */
    void generate(ProgramNode *program);

    /* Emit IR to file or stdout */
    void emitIR(const std::string &outFile = "");

    /* Accessors */
    llvm::Module *getModule() { return module.get(); }

private:
    llvm::LLVMContext              context;
    std::unique_ptr<llvm::Module>  module;
    llvm::IRBuilder<>              builder;
    SymbolTable                    symTable;

    /* Current function being compiled */
    llvm::Function *currentFunc = nullptr;

    /* Cached external function declarations */
    llvm::Function *printfFunc  = nullptr;
    llvm::Function *atoiFunc    = nullptr;

    /* LLVM type helpers */
    llvm::Type *llvmType(TypeKind t);

    /* Declare external C functions */
    void declareExternals();

    /* Generate global main with argc/argv signature */
    void generateMain(FuncDeclNode *node);

    /* Code generation for each node type */
    void     genDecl(ASTNode *node);
    void     genFuncDecl(FuncDeclNode *node);
    llvm::Value *genStmt(ASTNode *node);
    llvm::Value *genVarDecl(VarDeclNode *node);
    llvm::Value *genArrayDecl(ArrayDeclNode *node);
    llvm::Value *genArrayRef(ArrayRefNode *node);
    llvm::Value *genArrayAssign(ArrayAssignNode *node);
    llvm::Value *genBlock(BlockNode *node);
    llvm::Value *genIf(IfNode *node);
    llvm::Value *genWhile(WhileNode *node);
    llvm::Value *genFor(ForNode *node);
    llvm::Value *genReturn(ReturnNode *node);
    llvm::Value *genPrintf(PrintfNode *node);
    llvm::Value *genExpr(ASTNode *node);
    llvm::Value *genBinOp(BinOpNode *node);
    llvm::Value *genUnOp(UnOpNode *node);
    llvm::Value *genAssign(AssignNode *node);
    llvm::Value *genCall(CallNode *node);
    llvm::Value *genArgc();
    llvm::Value *genArgv(ArgvNode *node);
    llvm::Value *genAtoi(AtoiNode *node);

    /* Helpers */
    llvm::AllocaInst *createEntryAlloca(llvm::Function *f,
                                         const std::string &name,
                                         llvm::Type *ty);
    void semanticError(int line, const std::string &msg);

    /* argc/argv storage (set by main) */
    llvm::Value *argcVal = nullptr;
    llvm::Value *argvVal = nullptr;
};
