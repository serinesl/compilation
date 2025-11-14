%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symtable.h"
#include "types.h"

// declare flex variables
extern FILE *yyin;
extern int yylex(void);
extern int yylineno;

// to hold the last declared type
Type last_decl_type;


// declare stuff used by bison/flex
void yyerror(const char *s);
int yylex(void);
%}

%union {
    int ival;
    float fval;
    int bval;
    char *sval;
    ExprInfo expr;
}

%token <sval> ID
%token <ival> INT_CONST
%token <fval> FLOAT_CONST
%token <bval> BOOL_CONST

%token INT_T FLOAT_T BOOL_T CONST
%token BEGIN_T END_T FOR_T IF_T ELSE_T
%token PLUS MINUS MUL DIV
%token ASSIGN EQ NE LT LE GT GE
%token LPAR RPAR LBRACE RBRACE SEMICOLON COMMA

%type <expr> arithmetic

%%

program:
    decls BEGIN_T instrs END_T
    ;

decls:
    /* empty */
  | decls decl
    ;

decl:
    CONST type ID ASSIGN INT_CONST SEMICOLON
      {
          if (symtable_find($3)) {
              fprintf(stderr, "Error: identifier '%s' declared twice at line %d\n", $3, yylineno);
          } else {
              symtable_insert($3, last_decl_type, 1); // constant
          }
          free($3);
      }
  | type id_list SEMICOLON
    ;

type:
    INT_T   { last_decl_type = TYPE_INT; }
  | FLOAT_T { last_decl_type = TYPE_FLOAT; }
  | BOOL_T  { last_decl_type = TYPE_BOOL; }
    ;

id_list:
    ID
      {
          if (symtable_find($1)) {
              fprintf(stderr, "Error: identifier '%s' declared twice at line %d\n", $1, yylineno);
          } else {
              symtable_insert($1, last_decl_type, 0);
          }
          free($1);
      }
  | id_list COMMA ID
      {
          if (symtable_find($3)) {
              fprintf(stderr, "Error: identifier '%s' declared twice at line %d\n", $3, yylineno);
          } else {
              symtable_insert($3, last_decl_type, 0);
          }
          free($3);
      }
    ;

instrs:
    /* empty */
  | instrs instr
    ;

instr:
    ID ASSIGN arithmetic SEMICOLON
      {
          if (!symtable_find($1)) {
              fprintf(stderr, "Error: undeclared identifier '%s' at line %d\n", $1, yylineno);
          }
          free($1);
      }
    ;

arithmetic:
    INT_CONST     { $$.type = TYPE_INT; $$.int_val = $1; }
  | FLOAT_CONST   { $$.type = TYPE_FLOAT; $$.float_val = $1; }
  | ID
      {
          if (!symtable_find($1)) {
              fprintf(stderr, "Error: undeclared variable '%s' at line %d\n", $1, yylineno);
          }
          free($1);
      }
  | arithmetic PLUS arithmetic
  | arithmetic MINUS arithmetic
  | arithmetic MUL arithmetic
  | arithmetic DIV arithmetic
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Syntax error at line %d: %s\n", yylineno, s);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        printf("Usage: %s <file>\n", argv[0]);
        return 1;
    }
    FILE *f = fopen(argv[1], "r");
    if (!f) {
        perror("Error opening file");
        return 1;
    }
    yyin = f;
    yyparse();
    fclose(f);
    printf("Parsing finished successfully \n");
    return 0;
}
