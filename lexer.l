%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "types.h"
#include "parser.tab.h"

int yycolumn = 1;
#define UPDATE_COLUMN() yycolumn += yyleng
%}

%%
[ \t\r]+               { UPDATE_COLUMN(); }
\n                     { UPDATE_COLUMN(); }
"BEGIN"                { UPDATE_COLUMN(); return BEGIN_T; }
"END"                  { UPDATE_COLUMN(); return END_T; }
"FOR"                  { UPDATE_COLUMN(); return FOR_T; }
"IF"                   { UPDATE_COLUMN(); return IF_T; }
"ELSE"                 { UPDATE_COLUMN(); return ELSE_T; }
"CONST"                { UPDATE_COLUMN(); return CONST; }
"INT"                  { UPDATE_COLUMN(); return INT_T; }
"FLOAT"                { UPDATE_COLUMN(); return FLOAT_T; }
"BOOL"                 { UPDATE_COLUMN(); return BOOL_T; }
"true"|"false"         { UPDATE_COLUMN(); yylval.bval = (strcmp(yytext, "true") == 0); return BOOL_CONST; }

"=="                   { UPDATE_COLUMN(); return EQ; }
"<>"                   { UPDATE_COLUMN(); return NE; }
"<="                   { UPDATE_COLUMN(); return LE; }
">="                   { UPDATE_COLUMN(); return GE; }
"<"                    { UPDATE_COLUMN(); return LT; }
">"                    { UPDATE_COLUMN(); return GT; }

"="                    { UPDATE_COLUMN(); return ASSIGN; }
"+"                    { UPDATE_COLUMN(); return PLUS; }
"-"                    { UPDATE_COLUMN(); return MINUS; }
"*"                    { UPDATE_COLUMN(); return MUL; }
"/"                    { UPDATE_COLUMN(); return DIV; }

";"                    { UPDATE_COLUMN(); return SEMICOLON; }
","                    { UPDATE_COLUMN(); return COMMA; }
"("                    { UPDATE_COLUMN(); return LPAR; }
")"                    { UPDATE_COLUMN(); return RPAR; }
"{"                    { UPDATE_COLUMN(); return LBRACE; }
"}"                    { UPDATE_COLUMN(); return RBRACE; }

[0-9]+\.[0-9]+         { UPDATE_COLUMN(); yylval.fval = atof(yytext); return FLOAT_CONST; }
[0-9]+                 { UPDATE_COLUMN(); yylval.ival = atoi(yytext); return INT_CONST; }
[a-zA-Z_][a-zA-Z0-9_]* { UPDATE_COLUMN(); yylval.sval = strdup(yytext); return ID; }

.                      { fprintf(stderr, "Unknown symbol '%s' at line %d\n", yytext, yylineno); }

%%

int yywrap(void) {
    return 1;
}

