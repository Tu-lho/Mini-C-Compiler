%{
/*
 * lexer.l - Mini-C Lexical Analyzer
 * Flex scanner for the Mini-C toy compiler
 * AI Tool used: Claude (Anthropic) - Prompt: "Generate a Flex lexer for a Mini-C language
 * supporting int, bool, float types, if/else, while, for, functions, I/O, and command-line args"
 */

#include <string>
#include <cstdlib>
#include "parser.tab.h"

int line_num = 1;

void lex_error(const char *msg) {
    fprintf(stderr, "Lexical error at line %d: %s near '%s'\n", line_num, msg, yytext);
}
%}

%option noyywrap
%option yylineno

/* Definitions */
DIGIT       [0-9]
LETTER      [a-zA-Z_]
INT_LIT     {DIGIT}+
FLOAT_LIT   {DIGIT}+"."{DIGIT}+
ID          {LETTER}({LETTER}|{DIGIT})*
STRING_LIT  \"([^\"\\]|\\.)*\"

%%

[ \t\r]+        { /* skip whitespace */ }
\n              { line_num++; }

"/*"            {
                    /* Block comment */
                    int c;
                    while ((c = yyinput()) != EOF) {
                        if (c == '\n') line_num++;
                        if (c == '*') {
                            int nc = yyinput();
                            if (nc == '/') break;
                            else unput(nc);
                        }
                    }
                }
"//"[^\n]*      { /* Line comment - skip */ }

    /* Keywords */
"int"           { return TOK_INT; }
"bool"          { return TOK_BOOL; }
"float"         { return TOK_FLOAT; }
"char"          { return TOK_CHAR; }
"void"          { return TOK_VOID; }
"if"            { return TOK_IF; }
"else"          { return TOK_ELSE; }
"while"         { return TOK_WHILE; }
"for"           { return TOK_FOR; }
"return"        { return TOK_RETURN; }
"true"          { yylval.bval = true; return TOK_TRUE; }
"false"         { yylval.bval = false; return TOK_FALSE; }
"printf"        { return TOK_PRINTF; }
"scanf"         { return TOK_SCANF; }
"argc"          { return TOK_ARGC; }
"argv"          { return TOK_ARGV; }
"atoi"          { return TOK_ATOI; }

    /* Operators */
"+"             { return TOK_PLUS; }
"-"             { return TOK_MINUS; }
"*"             { return TOK_STAR; }
"/"             { return TOK_SLASH; }
"%"             { return TOK_MOD; }
"=="            { return TOK_EQ; }
"!="            { return TOK_NEQ; }
"<"             { return TOK_LT; }
"<="            { return TOK_LE; }
">"             { return TOK_GT; }
">="            { return TOK_GE; }
"&&"            { return TOK_AND; }
"||"            { return TOK_OR; }
"!"             { return TOK_NOT; }
"="             { return TOK_ASSIGN; }
"++"            { return TOK_INC; }
"--"            { return TOK_DEC; }

    /* Delimiters */
"("             { return TOK_LPAREN; }
")"             { return TOK_RPAREN; }
"{"             { return TOK_LBRACE; }
"}"             { return TOK_RBRACE; }
"["             { return TOK_LBRACKET; }
"]"             { return TOK_RBRACKET; }
";"             { return TOK_SEMI; }
","             { return TOK_COMMA; }

    /* Literals */
{FLOAT_LIT}     { yylval.fval = atof(yytext); return TOK_FLOAT_LIT; }
{INT_LIT}       { yylval.ival = atoi(yytext); return TOK_INT_LIT; }
{STRING_LIT}    {
                    /* Remove surrounding quotes */
                    std::string s(yytext + 1, strlen(yytext) - 2);
                    yylval.sval = strdup(s.c_str());
                    return TOK_STRING_LIT;
                }

{ID}            { yylval.sval = strdup(yytext); return TOK_ID; }

.               { lex_error("unexpected character"); }

%%
