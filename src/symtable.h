#pragma once
/*
 * symtable.h - Symbol Table for Mini-C
 * Scoped symbol table using a stack of hash maps
 * AI Tool used: Claude (Anthropic)
 */

#include "ast.h"
#include <string>
#include <unordered_map>
#include <vector>
#include <stdexcept>

// Forward-declare LLVM type to avoid pulling llvm headers here
#include <llvm/IR/Value.h>

struct Symbol {
    std::string name;
    TypeKind    type;
    llvm::Value *llvmVal;   // alloca or function value
    bool        isFunc;
    TypeKind    retType;    // only for functions
    std::vector<TypeKind> paramTypes;
    bool        isArray;
    int         arraySize;

    Symbol() : type(TYPE_UNKNOWN), llvmVal(nullptr), isFunc(false), retType(TYPE_UNKNOWN), isArray(false), arraySize(0) {}
    Symbol(const std::string &n, TypeKind t, llvm::Value *v = nullptr)
        : name(n), type(t), llvmVal(v), isFunc(false), retType(TYPE_UNKNOWN), isArray(false), arraySize(0) {}
};

class SymbolTable {
public:
    void pushScope()  { scopes.push_back({}); }
    void popScope()   { if (!scopes.empty()) scopes.pop_back(); }

    void declare(const std::string &name, const Symbol &sym) {
        if (scopes.empty()) scopes.push_back({});
        auto &top = scopes.back();
        if (top.count(name)) {
            throw std::runtime_error("Redeclaration of '" + name + "'");
        }
        top[name] = sym;
    }

    Symbol *lookup(const std::string &name) {
        for (int i = (int)scopes.size() - 1; i >= 0; i--) {
            auto it = scopes[i].find(name);
            if (it != scopes[i].end()) return &it->second;
        }
        return nullptr;
    }

    /* Update llvmVal for an existing symbol (used after alloca) */
    void setLLVMVal(const std::string &name, llvm::Value *val) {
        for (int i = (int)scopes.size() - 1; i >= 0; i--) {
            auto it = scopes[i].find(name);
            if (it != scopes[i].end()) { it->second.llvmVal = val; return; }
        }
        throw std::runtime_error("Symbol not found: " + name);
    }

private:
    std::vector<std::unordered_map<std::string, Symbol>> scopes;
};
