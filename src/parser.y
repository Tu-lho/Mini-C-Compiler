%code requires {
#include <string>
#include <vector>
#include "ast.h"
}

%{
/*
 * parser.y - Mini-C Grammar and Parser
 * Bison grammar file with semantic actions for the Mini-C toy compiler
 * AI Tool used: Claude (Anthropic) - Prompt: "Generate a Bison parser for Mini-C with full AST,
 * supporting declarations, control flow, functions, I/O and LLVM codegen hooks"
 */

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "ast.h"

extern int yylex();
extern int line_num;
void yyerror(const char *s);

/* Root of the AST */
ProgramNode *ast_root = nullptr;
%}

%union {
    int         ival;
    float       fval;
    bool        bval;
    char       *sval;
    ASTNode    *node;
    TypeKind    type;
    std::vector<ASTNode*>    *stmtlist;
    std::vector<ParamNode*>  *paramlist;
    std::vector<ASTNode*>    *arglist;
}

/* Tokens */
%token TOK_INT TOK_BOOL TOK_FLOAT TOK_VOID TOK_CHAR
%token TOK_IF TOK_ELSE TOK_WHILE TOK_FOR TOK_RETURN
%token TOK_PRINTF TOK_SCANF TOK_ARGC TOK_ARGV TOK_ATOI
%token TOK_PLUS TOK_MINUS TOK_STAR TOK_SLASH TOK_MOD
%token TOK_EQ TOK_NEQ TOK_LT TOK_LE TOK_GT TOK_GE
%token TOK_AND TOK_OR TOK_NOT
%token TOK_ASSIGN TOK_INC TOK_DEC
%token TOK_LPAREN TOK_RPAREN TOK_LBRACE TOK_RBRACE TOK_LBRACKET TOK_RBRACKET
%token TOK_SEMI TOK_COMMA

%token <ival> TOK_INT_LIT
%token <fval> TOK_FLOAT_LIT
%token <bval> TOK_TRUE TOK_FALSE
%token <sval> TOK_STRING_LIT TOK_ID

%type <node>      program decl func_decl var_decl stmt expr
%type <node>      if_stmt while_stmt for_stmt return_stmt block
%type <node>      expr_stmt printf_stmt for_init
%type <node>      for_update
%type <type>      type_spec
%type <stmtlist>  decl_list stmt_list
%type <paramlist> param_list param_list_ne
%type <arglist>   arg_list arg_list_ne

/* Operator precedence (lowest to highest) */
%right TOK_ASSIGN
%left  TOK_OR
%left  TOK_AND
%left  TOK_EQ TOK_NEQ
%left  TOK_LT TOK_LE TOK_GT TOK_GE
%left  TOK_PLUS TOK_MINUS
%left  TOK_STAR TOK_SLASH TOK_MOD
%right TOK_NOT UMINUS
%left  TOK_INC TOK_DEC

%nonassoc TOK_LOWER_THAN_ELSE
%nonassoc TOK_ELSE

%%

/* ────────────── Program ────────────── */
program
    : decl_list
        {
            ast_root = new ProgramNode($1);
            $$ = ast_root;
        }
    ;

decl_list
    : decl_list decl   { $1->push_back($2); $$ = $1; }
    | decl             { $$ = new std::vector<ASTNode*>(); $$->push_back($1); }
    ;

decl
    : func_decl  { $$ = $1; }
    | var_decl   { $$ = $1; }
    ;

/* ────────────── Types ────────────── */
type_spec
    : TOK_INT    { $$ = TYPE_INT; }
    | TOK_BOOL   { $$ = TYPE_BOOL; }
    | TOK_FLOAT  { $$ = TYPE_FLOAT; }
    | TOK_VOID   { $$ = TYPE_VOID; }
    | TOK_CHAR   { $$ = TYPE_INT; }      /* char treated as int8-ish; only meaningful via pointer (char*) */
    | type_spec TOK_STAR { $$ = $1; }    /* pointer suffix, e.g. char **argv — pointee tracked by AST, not type_spec itself */
    ;

/* ────────────── Variable Declaration ────────────── */
var_decl
    : type_spec TOK_ID TOK_SEMI
        { $$ = new VarDeclNode($1, $2, nullptr, line_num); }
    | type_spec TOK_ID TOK_ASSIGN expr TOK_SEMI
        { $$ = new VarDeclNode($1, $2, $4, line_num); }
    | type_spec TOK_ID TOK_LBRACKET TOK_INT_LIT TOK_RBRACKET TOK_SEMI
        { $$ = new ArrayDeclNode($1, $2, $4, line_num); }
    ;

/* ────────────── Function Declaration ────────────── */
func_decl
    : type_spec TOK_ID TOK_LPAREN param_list TOK_RPAREN block
        { $$ = new FuncDeclNode($1, $2, $4, dynamic_cast<BlockNode*>($6), line_num); }
    ;

param_list
    : param_list_ne  { $$ = $1; }
    | TOK_INT TOK_ARGC TOK_COMMA TOK_CHAR TOK_STAR TOK_STAR TOK_ARGV
        {
            /* Special-cased literal main(int argc, char **argv) signature.
               argc/argv are reserved keywords (used as builtins elsewhere),
               so they can't be parsed as plain TOK_ID parameter names.
               CodeGen::genFuncDecl() binds argc/argv from the LLVM function
               args directly for "main" and ignores this list's contents. */
            $$ = new std::vector<ParamNode*>();
            $$->push_back(new ParamNode(TYPE_INT, "argc", line_num));
            $$->push_back(new ParamNode(TYPE_INT, "argv", line_num));
        }
    | /* empty */    { $$ = new std::vector<ParamNode*>(); }
    ;

param_list_ne
    : param_list_ne TOK_COMMA type_spec TOK_ID
        { $1->push_back(new ParamNode($3, $4, line_num)); $$ = $1; }
    | type_spec TOK_ID
        {
            $$ = new std::vector<ParamNode*>();
            $$->push_back(new ParamNode($1, $2, line_num));
        }
    ;

/* ────────────── Block ────────────── */
block
    : TOK_LBRACE stmt_list TOK_RBRACE
        { $$ = new BlockNode($2, line_num); }
    | TOK_LBRACE TOK_RBRACE
        { $$ = new BlockNode(new std::vector<ASTNode*>(), line_num); }
    ;

stmt_list
    : stmt_list stmt  { $1->push_back($2); $$ = $1; }
    | stmt            { $$ = new std::vector<ASTNode*>(); $$->push_back($1); }
    ;

/* ────────────── Statements ────────────── */
stmt
    : var_decl       { $$ = $1; }
    | if_stmt        { $$ = $1; }
    | while_stmt     { $$ = $1; }
    | for_stmt       { $$ = $1; }
    | return_stmt    { $$ = $1; }
    | block          { $$ = $1; }
    | expr_stmt      { $$ = $1; }
    | printf_stmt    { $$ = $1; }
    ;

expr_stmt
    : expr TOK_SEMI  { $$ = new ExprStmtNode($1, line_num); }
    ;

if_stmt
    : TOK_IF TOK_LPAREN expr TOK_RPAREN stmt %prec TOK_LOWER_THAN_ELSE
        { $$ = new IfNode($3, $5, nullptr, line_num); }
    | TOK_IF TOK_LPAREN expr TOK_RPAREN stmt TOK_ELSE stmt
        { $$ = new IfNode($3, $5, $7, line_num); }
    ;

while_stmt
    : TOK_WHILE TOK_LPAREN expr TOK_RPAREN stmt
        { $$ = new WhileNode($3, $5, line_num); }
    ;

for_stmt
    : TOK_FOR TOK_LPAREN for_init expr TOK_SEMI for_update TOK_RPAREN stmt
        { $$ = new ForNode($3, $4, $6, $8, line_num); }
    ;

/* for_init and for_update handled as raw nodes stored inside ForNode */
for_init
    : var_decl        { $$ = $1; }
    | expr TOK_SEMI   { $$ = new ExprStmtNode($1, line_num); }
    | TOK_SEMI        { $$ = nullptr; }
    ;

for_update
    : expr   { $$ = $1; }
    | /* */ { $$ = nullptr; }
    ;

return_stmt
    : TOK_RETURN expr TOK_SEMI  { $$ = new ReturnNode($2, line_num); }
    | TOK_RETURN TOK_SEMI       { $$ = new ReturnNode(nullptr, line_num); }
    ;

printf_stmt
    : TOK_PRINTF TOK_LPAREN TOK_STRING_LIT TOK_RPAREN TOK_SEMI
        { $$ = new PrintfNode($3, new std::vector<ASTNode*>(), line_num); }
    | TOK_PRINTF TOK_LPAREN TOK_STRING_LIT TOK_COMMA arg_list TOK_RPAREN TOK_SEMI
        { $$ = new PrintfNode($3, $5, line_num); }
    ;

/* ────────────── Expressions ────────────── */
arg_list
    : arg_list_ne  { $$ = $1; }
    | /* empty */  { $$ = new std::vector<ASTNode*>(); }
    ;

arg_list_ne
    : arg_list_ne TOK_COMMA expr  { $1->push_back($3); $$ = $1; }
    | expr                         { $$ = new std::vector<ASTNode*>(); $$->push_back($1); }
    ;

expr
    : expr TOK_PLUS  expr   { $$ = new BinOpNode(OP_ADD, $1, $3, line_num); }
    | expr TOK_MINUS expr   { $$ = new BinOpNode(OP_SUB, $1, $3, line_num); }
    | expr TOK_STAR  expr   { $$ = new BinOpNode(OP_MUL, $1, $3, line_num); }
    | expr TOK_SLASH expr   { $$ = new BinOpNode(OP_DIV, $1, $3, line_num); }
    | expr TOK_MOD   expr   { $$ = new BinOpNode(OP_MOD, $1, $3, line_num); }
    | expr TOK_EQ    expr   { $$ = new BinOpNode(OP_EQ,  $1, $3, line_num); }
    | expr TOK_NEQ   expr   { $$ = new BinOpNode(OP_NEQ, $1, $3, line_num); }
    | expr TOK_LT    expr   { $$ = new BinOpNode(OP_LT,  $1, $3, line_num); }
    | expr TOK_LE    expr   { $$ = new BinOpNode(OP_LE,  $1, $3, line_num); }
    | expr TOK_GT    expr   { $$ = new BinOpNode(OP_GT,  $1, $3, line_num); }
    | expr TOK_GE    expr   { $$ = new BinOpNode(OP_GE,  $1, $3, line_num); }
    | expr TOK_AND   expr   { $$ = new BinOpNode(OP_AND, $1, $3, line_num); }
    | expr TOK_OR    expr   { $$ = new BinOpNode(OP_OR,  $1, $3, line_num); }
    | TOK_NOT expr          { $$ = new UnOpNode(UOP_NOT,  $2, line_num); }
    | TOK_MINUS expr %prec UMINUS { $$ = new UnOpNode(UOP_NEG, $2, line_num); }
    | TOK_ID TOK_ASSIGN expr
        { $$ = new AssignNode($1, $3, line_num); }
    | TOK_ID TOK_LBRACKET expr TOK_RBRACKET TOK_ASSIGN expr
        { $$ = new ArrayAssignNode($1, $3, $6, line_num); }
    | TOK_ID TOK_LBRACKET expr TOK_RBRACKET
        { $$ = new ArrayRefNode($1, $3, line_num); }
    | TOK_ID TOK_INC
        { $$ = new UnOpNode(UOP_POST_INC, new VarRefNode($1, line_num), line_num); }
    | TOK_ID TOK_DEC
        { $$ = new UnOpNode(UOP_POST_DEC, new VarRefNode($1, line_num), line_num); }
    | TOK_INC TOK_ID
        { $$ = new UnOpNode(UOP_PRE_INC, new VarRefNode($2, line_num), line_num); }
    | TOK_DEC TOK_ID
        { $$ = new UnOpNode(UOP_PRE_DEC, new VarRefNode($2, line_num), line_num); }
    | TOK_ID TOK_LPAREN arg_list TOK_RPAREN
        { $$ = new CallNode($1, $3, line_num); }
    | TOK_ATOI TOK_LPAREN expr TOK_RPAREN
        { $$ = new AtoiNode($3, line_num); }
    | TOK_ARGV TOK_LBRACKET expr TOK_RBRACKET
        { $$ = new ArgvNode($3, line_num); }
    | TOK_ARGC
        { $$ = new ArgcNode(line_num); }
    | TOK_LPAREN expr TOK_RPAREN { $$ = $2; }
    | TOK_INT_LIT       { $$ = new IntLitNode($1, line_num); }
    | TOK_FLOAT_LIT     { $$ = new FloatLitNode($1, line_num); }
    | TOK_TRUE          { $$ = new BoolLitNode(true, line_num); }
    | TOK_FALSE         { $$ = new BoolLitNode(false, line_num); }
    | TOK_STRING_LIT    { $$ = new StrLitNode($1, line_num); }
    | TOK_ID            { $$ = new VarRefNode($1, line_num); }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Parse error at line %d: %s\n", line_num, s);
    exit(1);
}
