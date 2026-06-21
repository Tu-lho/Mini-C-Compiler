/*
 * ast.cpp - AST dump implementations for debugging
 */
#include "ast.h"
#include <iostream>

static void pad(int n) { for (int i = 0; i < n; i++) std::cout << "  "; }

void ProgramNode::dump(int indent) const {
    pad(indent); std::cout << "[Program]\n";
    for (auto *d : *decls) d->dump(indent + 1);
}
void ParamNode::dump(int indent) const {
    pad(indent); std::cout << "[Param " << typeKindToStr(type) << " " << name << "]\n";
}
void VarDeclNode::dump(int indent) const {
    pad(indent); std::cout << "[VarDecl " << typeKindToStr(type) << " " << name << "]\n";
    if (init) init->dump(indent + 1);
}
void FuncDeclNode::dump(int indent) const {
    pad(indent); std::cout << "[FuncDecl " << typeKindToStr(retType) << " " << name << "]\n";
    for (auto *p : *params) p->dump(indent + 1);
    if (body) body->dump(indent + 1);
}
void BlockNode::dump(int indent) const {
    pad(indent); std::cout << "[Block]\n";
    for (auto *s : *stmts) s->dump(indent + 1);
}
void IfNode::dump(int indent) const {
    pad(indent); std::cout << "[If]\n";
    cond->dump(indent + 1);
    thenBranch->dump(indent + 1);
    if (elseBranch) elseBranch->dump(indent + 1);
}
void WhileNode::dump(int indent) const {
    pad(indent); std::cout << "[While]\n";
    cond->dump(indent + 1);
    body->dump(indent + 1);
}
void ForNode::dump(int indent) const {
    pad(indent); std::cout << "[For]\n";
    if (init)   init->dump(indent + 1);
    if (cond)   cond->dump(indent + 1);
    if (update) update->dump(indent + 1);
    body->dump(indent + 1);
}
void ReturnNode::dump(int indent) const {
    pad(indent); std::cout << "[Return]\n";
    if (value) value->dump(indent + 1);
}
void ExprStmtNode::dump(int indent) const {
    pad(indent); std::cout << "[ExprStmt]\n";
    expr->dump(indent + 1);
}
void PrintfNode::dump(int indent) const {
    pad(indent); std::cout << "[Printf \"" << fmt << "\"]\n";
    for (auto *a : *args) a->dump(indent + 1);
}
void BinOpNode::dump(int indent) const {
    static const char *ops[] = {"+","-","*","/","%","==","!=","<","<=",">",">=","&&","||"};
    pad(indent); std::cout << "[BinOp " << ops[op] << "]\n";
    left->dump(indent + 1); right->dump(indent + 1);
}
void UnOpNode::dump(int indent) const {
    static const char *ops[] = {"!","-","i++","i--","++i","--i"};
    pad(indent); std::cout << "[UnOp " << ops[op] << "]\n";
    operand->dump(indent + 1);
}
void AssignNode::dump(int indent) const {
    pad(indent); std::cout << "[Assign " << name << "]\n";
    value->dump(indent + 1);
}
void CallNode::dump(int indent) const {
    pad(indent); std::cout << "[Call " << name << "]\n";
    for (auto *a : *args) a->dump(indent + 1);
}
void IntLitNode::dump(int indent) const {
    pad(indent); std::cout << "[IntLit " << value << "]\n";
}
void FloatLitNode::dump(int indent) const {
    pad(indent); std::cout << "[FloatLit " << value << "]\n";
}
void BoolLitNode::dump(int indent) const {
    pad(indent); std::cout << "[BoolLit " << (value ? "true" : "false") << "]\n";
}
void StrLitNode::dump(int indent) const {
    pad(indent); std::cout << "[StrLit \"" << value << "\"]\n";
}
void VarRefNode::dump(int indent) const {
    pad(indent); std::cout << "[VarRef " << name << "]\n";
}
void ArrayDeclNode::dump(int indent) const {
    pad(indent); std::cout << "[ArrayDecl " << typeKindToStr(elemType) << " " << name << "[" << size << "]]\n";
}
void ArrayRefNode::dump(int indent) const {
    pad(indent); std::cout << "[ArrayRef " << name << "]\n";
    index->dump(indent + 1);
}
void ArrayAssignNode::dump(int indent) const {
    pad(indent); std::cout << "[ArrayAssign " << name << "]\n";
    index->dump(indent + 1);
    value->dump(indent + 1);
}
void ArgcNode::dump(int indent) const {
    pad(indent); std::cout << "[Argc]\n";
}
void ArgvNode::dump(int indent) const {
    pad(indent); std::cout << "[Argv]\n";
    index->dump(indent + 1);
}
void AtoiNode::dump(int indent) const {
    pad(indent); std::cout << "[Atoi]\n";
    arg->dump(indent + 1);
}
