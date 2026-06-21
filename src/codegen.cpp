/*
 * codegen.cpp - LLVM C++ API Code Generation for Mini-C
 * AI Tool used: Claude (Anthropic)
 */

#include "codegen.h"
#include <llvm/IR/Constants.h>
#include <llvm/IR/BasicBlock.h>
#include <llvm/IR/DerivedTypes.h>
#include <llvm/Support/FileSystem.h>
#include <stdexcept>
#include <cstdio>

CodeGen::CodeGen(const std::string &moduleName)
    : module(std::make_unique<llvm::Module>(moduleName, context))
    , builder(context)
{}

/* ─────────────────────────────────────────── */
/*  Type mapping                               */
/* ─────────────────────────────────────────── */
llvm::Type *CodeGen::llvmType(TypeKind t) {
    switch (t) {
        case TYPE_INT:    return llvm::Type::getInt32Ty(context);
        case TYPE_BOOL:   return llvm::Type::getInt1Ty(context);
        case TYPE_FLOAT:  return llvm::Type::getFloatTy(context);
        case TYPE_VOID:   return llvm::Type::getVoidTy(context);
        default:
            throw std::runtime_error("Unsupported type in codegen");
    }
}

/* ─────────────────────────────────────────── */
/*  Alloca helper (always in entry block)      */
/* ─────────────────────────────────────────── */
llvm::AllocaInst *CodeGen::createEntryAlloca(llvm::Function *f,
                                              const std::string &name,
                                              llvm::Type *ty) {
    llvm::IRBuilder<> tmp(&f->getEntryBlock(),
                          f->getEntryBlock().begin());
    return tmp.CreateAlloca(ty, nullptr, name);
}

/* ─────────────────────────────────────────── */
/*  Extern declarations (printf, atoi)         */
/* ─────────────────────────────────────────── */
void CodeGen::declareExternals() {
    // printf: int printf(i8*, ...)
    llvm::FunctionType *pfTy = llvm::FunctionType::get(
        llvm::Type::getInt32Ty(context),
        { llvm::PointerType::get(context, 0) },
        true /*vararg*/);
    printfFunc = llvm::Function::Create(
        pfTy, llvm::Function::ExternalLinkage, "printf", module.get());

    // atoi: int atoi(i8*)
    llvm::FunctionType *atoiTy = llvm::FunctionType::get(
        llvm::Type::getInt32Ty(context),
        { llvm::PointerType::get(context, 0) },
        false);
    atoiFunc = llvm::Function::Create(
        atoiTy, llvm::Function::ExternalLinkage, "atoi", module.get());
}

/* ─────────────────────────────────────────── */
/*  Top-level generation                       */
/* ─────────────────────────────────────────── */
void CodeGen::generate(ProgramNode *program) {
    declareExternals();
    symTable.pushScope(); // global scope

    // First pass: declare all functions so they can be mutually recursive
    for (auto *decl : *program->decls) {
        if (auto *fd = dynamic_cast<FuncDeclNode*>(decl)) {
            // Build LLVM function type
            std::vector<llvm::Type*> paramTys;
            std::vector<TypeKind>    paramKinds;

            bool isMain = (fd->name == "main");
            if (isMain) {
                // main(int argc, char **argv)
                paramTys.push_back(llvm::Type::getInt32Ty(context));
                paramTys.push_back(llvm::PointerType::get(context, 0));
            } else {
                for (auto *p : *fd->params) {
                    paramTys.push_back(llvmType(p->type));
                    paramKinds.push_back(p->type);
                }
            }

            llvm::FunctionType *fty = llvm::FunctionType::get(
                llvmType(fd->retType), paramTys, false);
            llvm::Function *f = llvm::Function::Create(
                fty, llvm::Function::ExternalLinkage, fd->name, module.get());

            Symbol sym;
            sym.name      = fd->name;
            sym.type      = fd->retType;
            sym.isFunc    = true;
            sym.retType   = fd->retType;
            sym.paramTypes = paramKinds;
            sym.llvmVal   = f;
            symTable.declare(fd->name, sym);
        }
    }

    // Second pass: generate bodies
    for (auto *decl : *program->decls) {
        genDecl(decl);
    }

    symTable.popScope();
}

void CodeGen::genDecl(ASTNode *node) {
    if (auto *fd = dynamic_cast<FuncDeclNode*>(node)) {
        genFuncDecl(fd);
    } else if (auto *vd = dynamic_cast<VarDeclNode*>(node)) {
        // Global variable (not supported deeply, but declare as constant)
        // For simplicity we only support global int/bool/float as zero-initialized
        llvm::Type *ty = llvmType(vd->type);
        llvm::GlobalVariable *gv = new llvm::GlobalVariable(
            *module, ty, false,
            llvm::GlobalValue::InternalLinkage,
            llvm::Constant::getNullValue(ty), vd->name);
        Symbol sym(vd->name, vd->type, gv);
        symTable.declare(vd->name, sym);
    }
}

/* ─────────────────────────────────────────── */
/*  Function generation                        */
/* ─────────────────────────────────────────── */
void CodeGen::genFuncDecl(FuncDeclNode *node) {
    llvm::Function *f = module->getFunction(node->name);
    if (!f) {
        semanticError(node->line, "Function not pre-declared: " + node->name);
        return;
    }
    currentFunc = f;

    llvm::BasicBlock *entry = llvm::BasicBlock::Create(context, "entry", f);
    builder.SetInsertPoint(entry);

    symTable.pushScope();

    bool isMain = (node->name == "main");

    if (isMain) {
        // Store argc and argv
        auto argIt = f->arg_begin();
        argcVal = &*argIt++;
        argcVal->setName("argc");
        argvVal = &*argIt;
        argvVal->setName("argv");
    } else {
        // Bind parameters to allocas
        auto argIt = f->arg_begin();
        for (auto *p : *node->params) {
            llvm::AllocaInst *alloca = createEntryAlloca(f, p->name, llvmType(p->type));
            builder.CreateStore(&*argIt, alloca);
            Symbol sym(p->name, p->type, alloca);
            symTable.declare(p->name, sym);
            argIt++;
        }
    }

    genBlock(node->body);

    // Ensure terminator
    llvm::BasicBlock *curr = builder.GetInsertBlock();
    if (!curr->getTerminator()) {
        if (node->retType == TYPE_VOID || isMain) {
            builder.CreateRet(llvm::ConstantInt::get(
                llvm::Type::getInt32Ty(context), 0));
        } else {
            builder.CreateRet(llvm::Constant::getNullValue(llvmType(node->retType)));
        }
    }

    symTable.popScope();
    llvm::verifyFunction(*f);
    currentFunc = nullptr;
}

/* ─────────────────────────────────────────── */
/*  Statements                                 */
/* ─────────────────────────────────────────── */
llvm::Value *CodeGen::genStmt(ASTNode *node) {
    if (!node) return nullptr;
    if (auto *n = dynamic_cast<VarDeclNode*>(node))    return genVarDecl(n);
    if (auto *n = dynamic_cast<ArrayDeclNode*>(node))  return genArrayDecl(n);
    if (auto *n = dynamic_cast<BlockNode*>(node))      return genBlock(n);
    if (auto *n = dynamic_cast<IfNode*>(node))         return genIf(n);
    if (auto *n = dynamic_cast<WhileNode*>(node))      return genWhile(n);
    if (auto *n = dynamic_cast<ForNode*>(node))        return genFor(n);
    if (auto *n = dynamic_cast<ReturnNode*>(node))     return genReturn(n);
    if (auto *n = dynamic_cast<PrintfNode*>(node))     return genPrintf(n);
    if (auto *n = dynamic_cast<ExprStmtNode*>(node))   return genExpr(n->expr);
    semanticError(node->line, "Unknown statement type");
    return nullptr;
}

llvm::Value *CodeGen::genVarDecl(VarDeclNode *node) {
    llvm::Type *ty = llvmType(node->type);
    llvm::AllocaInst *alloca = createEntryAlloca(currentFunc, node->name, ty);

    llvm::Value *initVal = nullptr;
    if (node->init) {
        initVal = genExpr(node->init);
        // Type coercions
        if (node->type == TYPE_FLOAT && initVal->getType()->isIntegerTy()) {
            initVal = builder.CreateSIToFP(initVal, llvm::Type::getFloatTy(context));
        }
    } else {
        initVal = llvm::Constant::getNullValue(ty);
    }
    builder.CreateStore(initVal, alloca);

    Symbol sym(node->name, node->type, alloca);
    symTable.declare(node->name, sym);
    return alloca;
}

llvm::Value *CodeGen::genArrayDecl(ArrayDeclNode *node) {
    llvm::Type *elemTy = llvmType(node->elemType);
    llvm::ArrayType *arrTy = llvm::ArrayType::get(elemTy, node->size);
    llvm::AllocaInst *alloca = createEntryAlloca(currentFunc, node->name, arrTy);

    Symbol sym(node->name, node->elemType, alloca);
    sym.isArray   = true;
    sym.arraySize = node->size;
    symTable.declare(node->name, sym);
    return alloca;
}

llvm::Value *CodeGen::genBlock(BlockNode *node) {
    symTable.pushScope();
    llvm::Value *last = nullptr;
    for (auto *stmt : *node->stmts) {
        last = genStmt(stmt);
        // Stop generating after a terminator
        if (builder.GetInsertBlock()->getTerminator()) break;
    }
    symTable.popScope();
    return last;
}

llvm::Value *CodeGen::genIf(IfNode *node) {
    llvm::Value *cond = genExpr(node->cond);
    // Ensure i1
    if (!cond->getType()->isIntegerTy(1)) {
        cond = builder.CreateICmpNE(cond,
            llvm::ConstantInt::get(cond->getType(), 0), "ifcond");
    }

    llvm::Function *f = builder.GetInsertBlock()->getParent();
    llvm::BasicBlock *thenBB  = llvm::BasicBlock::Create(context, "then", f);
    llvm::BasicBlock *elseBB  = llvm::BasicBlock::Create(context, "else");
    llvm::BasicBlock *mergeBB = llvm::BasicBlock::Create(context, "ifcont");

    builder.CreateCondBr(cond, thenBB, elseBB);

    // Then
    builder.SetInsertPoint(thenBB);
    genStmt(node->thenBranch);
    if (!builder.GetInsertBlock()->getTerminator())
        builder.CreateBr(mergeBB);

    // Else
    elseBB->insertInto(f);
    builder.SetInsertPoint(elseBB);
    if (node->elseBranch) genStmt(node->elseBranch);
    if (!builder.GetInsertBlock()->getTerminator())
        builder.CreateBr(mergeBB);

    mergeBB->insertInto(f);
    builder.SetInsertPoint(mergeBB);
    return nullptr;
}

llvm::Value *CodeGen::genWhile(WhileNode *node) {
    llvm::Function *f = builder.GetInsertBlock()->getParent();
    llvm::BasicBlock *condBB = llvm::BasicBlock::Create(context, "whilecond", f);
    llvm::BasicBlock *bodyBB = llvm::BasicBlock::Create(context, "whilebody", f);
    llvm::BasicBlock *endBB  = llvm::BasicBlock::Create(context, "whileend",  f);

    builder.CreateBr(condBB);
    builder.SetInsertPoint(condBB);

    llvm::Value *cond = genExpr(node->cond);
    if (!cond->getType()->isIntegerTy(1)) {
        cond = builder.CreateICmpNE(cond,
            llvm::ConstantInt::get(cond->getType(), 0), "whilecond");
    }
    builder.CreateCondBr(cond, bodyBB, endBB);

    builder.SetInsertPoint(bodyBB);
    genStmt(node->body);
    if (!builder.GetInsertBlock()->getTerminator())
        builder.CreateBr(condBB);

    builder.SetInsertPoint(endBB);
    return nullptr;
}

llvm::Value *CodeGen::genFor(ForNode *node) {
    llvm::Function *f = builder.GetInsertBlock()->getParent();

    symTable.pushScope();
    if (node->init) genStmt(node->init);

    llvm::BasicBlock *condBB = llvm::BasicBlock::Create(context, "forcond", f);
    llvm::BasicBlock *bodyBB = llvm::BasicBlock::Create(context, "forbody", f);
    llvm::BasicBlock *endBB  = llvm::BasicBlock::Create(context, "forend",  f);

    builder.CreateBr(condBB);
    builder.SetInsertPoint(condBB);

    if (node->cond) {
        llvm::Value *cond = genExpr(node->cond);
        if (!cond->getType()->isIntegerTy(1)) {
            cond = builder.CreateICmpNE(cond,
                llvm::ConstantInt::get(cond->getType(), 0));
        }
        builder.CreateCondBr(cond, bodyBB, endBB);
    } else {
        builder.CreateBr(bodyBB);
    }

    builder.SetInsertPoint(bodyBB);
    genStmt(node->body);
    if (!builder.GetInsertBlock()->getTerminator()) {
        if (node->update) genExpr(node->update);
        builder.CreateBr(condBB);
    }

    builder.SetInsertPoint(endBB);
    symTable.popScope();
    return nullptr;
}

llvm::Value *CodeGen::genReturn(ReturnNode *node) {
    if (node->value) {
        llvm::Value *v = genExpr(node->value);
        return builder.CreateRet(v);
    }
    return builder.CreateRetVoid();
}

/* ─────────────────────────────────────────── */
/*  printf                                     */
/* ─────────────────────────────────────────── */
llvm::Value *CodeGen::genPrintf(PrintfNode *node) {
    // Process escape sequences in format string
    std::string fmt = node->fmt;
    // Replace \\n with actual newline for LLVM
    std::string processed;
    for (size_t i = 0; i < fmt.size(); i++) {
        if (fmt[i] == '\\' && i + 1 < fmt.size()) {
            switch (fmt[i+1]) {
                case 'n': processed += '\n'; i++; break;
                case 't': processed += '\t'; i++; break;
                case '\\': processed += '\\'; i++; break;
                default: processed += fmt[i]; break;
            }
        } else {
            processed += fmt[i];
        }
    }

    llvm::Value *fmtStr = builder.CreateGlobalStringPtr(processed, "fmt");

    std::vector<llvm::Value*> callArgs;
    callArgs.push_back(fmtStr);

    for (auto *arg : *node->args) {
        llvm::Value *v = genExpr(arg);
        // Promote float to double for printf varargs
        if (v->getType()->isFloatTy()) {
            v = builder.CreateFPExt(v, llvm::Type::getDoubleTy(context));
        }
        callArgs.push_back(v);
    }

    return builder.CreateCall(printfFunc, callArgs, "printfcall");
}

/* ─────────────────────────────────────────── */
/*  Expressions                                */
/* ─────────────────────────────────────────── */
llvm::Value *CodeGen::genExpr(ASTNode *node) {
    if (!node) return nullptr;

    if (auto *n = dynamic_cast<IntLitNode*>(node))
        return llvm::ConstantInt::get(llvm::Type::getInt32Ty(context), n->value);

    if (auto *n = dynamic_cast<FloatLitNode*>(node))
        return llvm::ConstantFP::get(llvm::Type::getFloatTy(context), n->value);

    if (auto *n = dynamic_cast<BoolLitNode*>(node))
        return llvm::ConstantInt::get(llvm::Type::getInt1Ty(context), n->value ? 1 : 0);

    if (auto *n = dynamic_cast<StrLitNode*>(node))
        return builder.CreateGlobalStringPtr(n->value, "str");

    if (auto *n = dynamic_cast<VarRefNode*>(node)) {
        Symbol *sym = symTable.lookup(n->name);
        if (!sym) semanticError(n->line, "Undefined variable: " + n->name);
        return builder.CreateLoad(llvmType(sym->type), sym->llvmVal, n->name);
    }

    if (auto *n = dynamic_cast<BinOpNode*>(node))   return genBinOp(n);
    if (auto *n = dynamic_cast<UnOpNode*>(node))    return genUnOp(n);
    if (auto *n = dynamic_cast<AssignNode*>(node))  return genAssign(n);
    if (auto *n = dynamic_cast<ArrayRefNode*>(node))    return genArrayRef(n);
    if (auto *n = dynamic_cast<ArrayAssignNode*>(node)) return genArrayAssign(n);
    if (auto *n = dynamic_cast<CallNode*>(node))    return genCall(n);
    if (auto *n = dynamic_cast<ArgcNode*>(node))    return genArgc();
    if (auto *n = dynamic_cast<ArgvNode*>(node))    return genArgv(n);
    if (auto *n = dynamic_cast<AtoiNode*>(node))    return genAtoi(n);

    semanticError(node->line, "Unknown expression type");
    return nullptr;
}

llvm::Value *CodeGen::genBinOp(BinOpNode *node) {
    llvm::Value *L = genExpr(node->left);
    llvm::Value *R = genExpr(node->right);

    bool isFloat = L->getType()->isFloatTy() || R->getType()->isFloatTy();

    if (isFloat) {
        if (L->getType()->isIntegerTy())
            L = builder.CreateSIToFP(L, llvm::Type::getFloatTy(context));
        if (R->getType()->isIntegerTy())
            R = builder.CreateSIToFP(R, llvm::Type::getFloatTy(context));
    }

    switch (node->op) {
        case OP_ADD:  return isFloat ? builder.CreateFAdd(L,R) : builder.CreateAdd(L,R);
        case OP_SUB:  return isFloat ? builder.CreateFSub(L,R) : builder.CreateSub(L,R);
        case OP_MUL:  return isFloat ? builder.CreateFMul(L,R) : builder.CreateMul(L,R);
        case OP_DIV:  return isFloat ? builder.CreateFDiv(L,R) : builder.CreateSDiv(L,R);
        case OP_MOD:  return builder.CreateSRem(L,R);
        case OP_EQ:   return isFloat ? builder.CreateFCmpOEQ(L,R) : builder.CreateICmpEQ(L,R);
        case OP_NEQ:  return isFloat ? builder.CreateFCmpONE(L,R) : builder.CreateICmpNE(L,R);
        case OP_LT:   return isFloat ? builder.CreateFCmpOLT(L,R) : builder.CreateICmpSLT(L,R);
        case OP_LE:   return isFloat ? builder.CreateFCmpOLE(L,R) : builder.CreateICmpSLE(L,R);
        case OP_GT:   return isFloat ? builder.CreateFCmpOGT(L,R) : builder.CreateICmpSGT(L,R);
        case OP_GE:   return isFloat ? builder.CreateFCmpOGE(L,R) : builder.CreateICmpSGE(L,R);
        case OP_AND:  return builder.CreateAnd(L,R);
        case OP_OR:   return builder.CreateOr(L,R);
        default: semanticError(node->line, "Unknown binary op"); return nullptr;
    }
}

llvm::Value *CodeGen::genUnOp(UnOpNode *node) {
    if (node->op == UOP_NOT) {
        llvm::Value *v = genExpr(node->operand);
        return builder.CreateNot(v, "not");
    }
    if (node->op == UOP_NEG) {
        llvm::Value *v = genExpr(node->operand);
        if (v->getType()->isFloatTy())
            return builder.CreateFNeg(v, "neg");
        return builder.CreateNeg(v, "neg");
    }

    // Inc/Dec: need lvalue
    auto *ref = dynamic_cast<VarRefNode*>(node->operand);
    if (!ref) { semanticError(node->line, "Inc/Dec requires variable"); return nullptr; }

    Symbol *sym = symTable.lookup(ref->name);
    if (!sym) { semanticError(node->line, "Undefined: " + ref->name); return nullptr; }

    llvm::Value *old = builder.CreateLoad(llvmType(sym->type), sym->llvmVal);
    llvm::Value *one = llvm::ConstantInt::get(llvmType(sym->type), 1);
    llvm::Value *newVal = nullptr;

    switch (node->op) {
        case UOP_POST_INC:
            newVal = builder.CreateAdd(old, one);
            builder.CreateStore(newVal, sym->llvmVal);
            return old;
        case UOP_POST_DEC:
            newVal = builder.CreateSub(old, one);
            builder.CreateStore(newVal, sym->llvmVal);
            return old;
        case UOP_PRE_INC:
            newVal = builder.CreateAdd(old, one);
            builder.CreateStore(newVal, sym->llvmVal);
            return newVal;
        case UOP_PRE_DEC:
            newVal = builder.CreateSub(old, one);
            builder.CreateStore(newVal, sym->llvmVal);
            return newVal;
        default: return nullptr;
    }
}

llvm::Value *CodeGen::genAssign(AssignNode *node) {
    Symbol *sym = symTable.lookup(node->name);
    if (!sym) semanticError(node->line, "Undefined variable: " + node->name);

    llvm::Value *val = genExpr(node->value);

    // Type coercion
    if (sym->type == TYPE_FLOAT && val->getType()->isIntegerTy())
        val = builder.CreateSIToFP(val, llvm::Type::getFloatTy(context));
    if (sym->type == TYPE_INT && val->getType()->isFloatTy())
        val = builder.CreateFPToSI(val, llvm::Type::getInt32Ty(context));

    builder.CreateStore(val, sym->llvmVal);
    return val;
}

llvm::Value *CodeGen::genArrayRef(ArrayRefNode *node) {
    Symbol *sym = symTable.lookup(node->name);
    if (!sym || !sym->isArray)
        semanticError(node->line, "Undefined array: " + node->name);

    llvm::Type *elemTy = llvmType(sym->type);
    llvm::Type *arrTy  = llvm::ArrayType::get(elemTy, sym->arraySize);
    llvm::Value *idx   = genExpr(node->index);

    llvm::Value *ptr = builder.CreateGEP(
        arrTy, sym->llvmVal,
        { llvm::ConstantInt::get(llvm::Type::getInt32Ty(context), 0), idx },
        node->name + "_elem");
    return builder.CreateLoad(elemTy, ptr, node->name + "_val");
}

llvm::Value *CodeGen::genArrayAssign(ArrayAssignNode *node) {
    Symbol *sym = symTable.lookup(node->name);
    if (!sym || !sym->isArray)
        semanticError(node->line, "Undefined array: " + node->name);

    llvm::Type *elemTy = llvmType(sym->type);
    llvm::Type *arrTy  = llvm::ArrayType::get(elemTy, sym->arraySize);
    llvm::Value *idx   = genExpr(node->index);
    llvm::Value *val   = genExpr(node->value);

    if (sym->type == TYPE_FLOAT && val->getType()->isIntegerTy())
        val = builder.CreateSIToFP(val, llvm::Type::getFloatTy(context));
    if (sym->type == TYPE_INT && val->getType()->isFloatTy())
        val = builder.CreateFPToSI(val, llvm::Type::getInt32Ty(context));

    llvm::Value *ptr = builder.CreateGEP(
        arrTy, sym->llvmVal,
        { llvm::ConstantInt::get(llvm::Type::getInt32Ty(context), 0), idx },
        node->name + "_elem");
    builder.CreateStore(val, ptr);
    return val;
}

llvm::Value *CodeGen::genCall(CallNode *node) {
    Symbol *sym = symTable.lookup(node->name);
    if (!sym || !sym->isFunc)
        semanticError(node->line, "Undefined function: " + node->name);

    llvm::Function *f = module->getFunction(node->name);
    if (!f) semanticError(node->line, "LLVM function not found: " + node->name);

    std::vector<llvm::Value*> args;
    for (auto *arg : *node->args) {
        args.push_back(genExpr(arg));
    }

    if (f->getReturnType()->isVoidTy())
        return builder.CreateCall(f, args);
    return builder.CreateCall(f, args, "calltmp");
}

llvm::Value *CodeGen::genArgc() {
    if (!argcVal)
        throw std::runtime_error("argc used outside main");
    return argcVal;
}

llvm::Value *CodeGen::genArgv(ArgvNode *node) {
    if (!argvVal)
        throw std::runtime_error("argv used outside main");

    llvm::Value *idx = genExpr(node->index);
    // argv is char**, get argv[idx]
    llvm::Value *ptr = builder.CreateGEP(
        llvm::PointerType::get(context, 0),
        argvVal, idx, "argvptr");
    return builder.CreateLoad(llvm::PointerType::get(context, 0), ptr, "argvload");
}

llvm::Value *CodeGen::genAtoi(AtoiNode *node) {
    llvm::Value *arg = genExpr(node->arg);
    return builder.CreateCall(atoiFunc, { arg }, "atoitmp");
}

/* ─────────────────────────────────────────── */
/*  IR output                                  */
/* ─────────────────────────────────────────── */
void CodeGen::emitIR(const std::string &outFile) {
    if (outFile.empty()) {
        module->print(llvm::outs(), nullptr);
    } else {
        std::error_code ec;
        llvm::raw_fd_ostream out(outFile, ec, llvm::sys::fs::OF_None);
        if (ec) throw std::runtime_error("Cannot open output: " + outFile);
        module->print(out, nullptr);
    }
}

void CodeGen::semanticError(int line, const std::string &msg) {
    fprintf(stderr, "Semantic error at line %d: %s\n", line, msg.c_str());
    exit(1);
}
