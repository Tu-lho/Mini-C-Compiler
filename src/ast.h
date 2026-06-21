#pragma once
/*
 * ast.h - Abstract Syntax Tree node definitions for Mini-C
 * AI Tool used: Claude (Anthropic) - Prompt: "Design a clean AST class hierarchy for Mini-C
 * compatible with LLVM C++ API codegen, visitor pattern"
 */

#include <string>
#include <vector>
#include <memory>
#include <iostream>

/* ───────── Type System ───────── */
enum TypeKind {
    TYPE_INT,
    TYPE_BOOL,
    TYPE_FLOAT,
    TYPE_VOID,
    TYPE_STRING,
    TYPE_UNKNOWN
};

inline std::string typeKindToStr(TypeKind t) {
    switch (t) {
        case TYPE_INT:    return "int";
        case TYPE_BOOL:   return "bool";
        case TYPE_FLOAT:  return "float";
        case TYPE_VOID:   return "void";
        case TYPE_STRING: return "string";
        default:          return "unknown";
    }
}

/* ───────── Binary / Unary Operators ───────── */
enum BinOp { OP_ADD, OP_SUB, OP_MUL, OP_DIV, OP_MOD,
             OP_EQ, OP_NEQ, OP_LT, OP_LE, OP_GT, OP_GE,
             OP_AND, OP_OR };

enum UnOp  { UOP_NOT, UOP_NEG, UOP_POST_INC, UOP_POST_DEC,
             UOP_PRE_INC, UOP_PRE_DEC };

/* ───────── Forward declarations ───────── */
struct ASTNode;
struct ParamNode;
struct BlockNode;

/* ───────── Base Node ───────── */
struct ASTNode {
    int line;
    explicit ASTNode(int l = 0) : line(l) {}
    virtual ~ASTNode() = default;
    virtual void dump(int indent = 0) const = 0;
};

/* ───────── Program ───────── */
struct ProgramNode : ASTNode {
    std::vector<ASTNode*> *decls;
    ProgramNode(std::vector<ASTNode*> *d, int l = 0)
        : ASTNode(l), decls(d) {}
    void dump(int indent = 0) const override;
};

/* ───────── Parameter ───────── */
struct ParamNode : ASTNode {
    TypeKind  type;
    std::string name;
    ParamNode(TypeKind t, const char *n, int l = 0)
        : ASTNode(l), type(t), name(n) {}
    void dump(int indent = 0) const override;
};

/* ───────── Variable Declaration ───────── */
struct VarDeclNode : ASTNode {
    TypeKind    type;
    std::string name;
    ASTNode    *init;   // nullable
    VarDeclNode(TypeKind t, const char *n, ASTNode *init_, int l = 0)
        : ASTNode(l), type(t), name(n), init(init_) {}
    void dump(int indent = 0) const override;
};

/* ───────── Function Declaration ───────── */
struct FuncDeclNode : ASTNode {
    TypeKind    retType;
    std::string name;
    std::vector<ParamNode*> *params;
    BlockNode  *body;
    FuncDeclNode(TypeKind rt, const char *n,
                 std::vector<ParamNode*> *p, BlockNode *b, int l = 0)
        : ASTNode(l), retType(rt), name(n), params(p), body(b) {}
    void dump(int indent = 0) const override;
};

/* ───────── Block ───────── */
struct BlockNode : ASTNode {
    std::vector<ASTNode*> *stmts;
    BlockNode(std::vector<ASTNode*> *s, int l = 0)
        : ASTNode(l), stmts(s) {}
    void dump(int indent = 0) const override;
};

/* ───────── If ───────── */
struct IfNode : ASTNode {
    ASTNode *cond, *thenBranch, *elseBranch;
    IfNode(ASTNode *c, ASTNode *t, ASTNode *e, int l = 0)
        : ASTNode(l), cond(c), thenBranch(t), elseBranch(e) {}
    void dump(int indent = 0) const override;
};

/* ───────── While ───────── */
struct WhileNode : ASTNode {
    ASTNode *cond, *body;
    WhileNode(ASTNode *c, ASTNode *b, int l = 0)
        : ASTNode(l), cond(c), body(b) {}
    void dump(int indent = 0) const override;
};

/* ───────── For ───────── */
struct ForNode : ASTNode {
    ASTNode *init, *cond, *update, *body;
    ForNode(ASTNode *i, ASTNode *c, ASTNode *u, ASTNode *b, int l = 0)
        : ASTNode(l), init(i), cond(c), update(u), body(b) {}
    void dump(int indent = 0) const override;
};

/* ───────── Return ───────── */
struct ReturnNode : ASTNode {
    ASTNode *value; // nullable
    ReturnNode(ASTNode *v, int l = 0) : ASTNode(l), value(v) {}
    void dump(int indent = 0) const override;
};

/* ───────── ExprStmt ───────── */
struct ExprStmtNode : ASTNode {
    ASTNode *expr;
    ExprStmtNode(ASTNode *e, int l = 0) : ASTNode(l), expr(e) {}
    void dump(int indent = 0) const override;
};

/* ───────── Printf ───────── */
struct PrintfNode : ASTNode {
    std::string fmt;
    std::vector<ASTNode*> *args;
    PrintfNode(const char *f, std::vector<ASTNode*> *a, int l = 0)
        : ASTNode(l), fmt(f), args(a) {}
    void dump(int indent = 0) const override;
};

/* ───────── Binary Op ───────── */
struct BinOpNode : ASTNode {
    BinOp    op;
    ASTNode *left, *right;
    BinOpNode(BinOp o, ASTNode *l_, ASTNode *r_, int l = 0)
        : ASTNode(l), op(o), left(l_), right(r_) {}
    void dump(int indent = 0) const override;
};

/* ───────── Unary Op ───────── */
struct UnOpNode : ASTNode {
    UnOp     op;
    ASTNode *operand;
    UnOpNode(UnOp o, ASTNode *e, int l = 0)
        : ASTNode(l), op(o), operand(e) {}
    void dump(int indent = 0) const override;
};

/* ───────── Assignment ───────── */
struct AssignNode : ASTNode {
    std::string name;
    ASTNode    *value;
    AssignNode(const char *n, ASTNode *v, int l = 0)
        : ASTNode(l), name(n), value(v) {}
    void dump(int indent = 0) const override;
};

/* ───────── Call ───────── */
struct CallNode : ASTNode {
    std::string name;
    std::vector<ASTNode*> *args;
    CallNode(const char *n, std::vector<ASTNode*> *a, int l = 0)
        : ASTNode(l), name(n), args(a) {}
    void dump(int indent = 0) const override;
};

/* ───────── Literals ───────── */
struct IntLitNode : ASTNode {
    int value;
    IntLitNode(int v, int l = 0) : ASTNode(l), value(v) {}
    void dump(int indent = 0) const override;
};

struct FloatLitNode : ASTNode {
    float value;
    FloatLitNode(float v, int l = 0) : ASTNode(l), value(v) {}
    void dump(int indent = 0) const override;
};

struct BoolLitNode : ASTNode {
    bool value;
    BoolLitNode(bool v, int l = 0) : ASTNode(l), value(v) {}
    void dump(int indent = 0) const override;
};

struct StrLitNode : ASTNode {
    std::string value;
    StrLitNode(const char *v, int l = 0) : ASTNode(l), value(v) {}
    void dump(int indent = 0) const override;
};

struct VarRefNode : ASTNode {
    std::string name;
    VarRefNode(const char *n, int l = 0) : ASTNode(l), name(n) {}
    void dump(int indent = 0) const override;
};

/* ───────── Array Declaration / Access ───────── */
struct ArrayDeclNode : ASTNode {
    TypeKind    elemType;
    std::string name;
    int         size;
    ArrayDeclNode(TypeKind t, const char *n, int sz, int l = 0)
        : ASTNode(l), elemType(t), name(n), size(sz) {}
    void dump(int indent = 0) const override;
};

struct ArrayRefNode : ASTNode {
    std::string name;
    ASTNode    *index;
    ArrayRefNode(const char *n, ASTNode *idx, int l = 0)
        : ASTNode(l), name(n), index(idx) {}
    void dump(int indent = 0) const override;
};

struct ArrayAssignNode : ASTNode {
    std::string name;
    ASTNode    *index;
    ASTNode    *value;
    ArrayAssignNode(const char *n, ASTNode *idx, ASTNode *v, int l = 0)
        : ASTNode(l), name(n), index(idx), value(v) {}
    void dump(int indent = 0) const override;
};

/* ───────── argc / argv / atoi ───────── */
struct ArgcNode : ASTNode {
    ArgcNode(int l = 0) : ASTNode(l) {}
    void dump(int indent = 0) const override;
};

struct ArgvNode : ASTNode {
    ASTNode *index;
    ArgvNode(ASTNode *i, int l = 0) : ASTNode(l), index(i) {}
    void dump(int indent = 0) const override;
};

struct AtoiNode : ASTNode {
    ASTNode *arg;
    AtoiNode(ASTNode *a, int l = 0) : ASTNode(l), arg(a) {}
    void dump(int indent = 0) const override;
};
