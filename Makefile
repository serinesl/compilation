# --- Lang_F Mini Compiler Makefile ---

# tools (for Windows version)
FLEX = win_flex
BISON = win_bison
CC = gcc

# files
LEX_FILE = lexer.l
YACC_FILE = parser.y

# generated files
LEX_C = lex.yy.c
YACC_C = parser.tab.c
YACC_H = parser.tab.h
OUTPUT = langf.exe

# compilation rules
all: $(OUTPUT)

$(YACC_C) $(YACC_H): $(YACC_FILE)
	$(BISON) -d -o $(YACC_C) $(YACC_FILE)

$(LEX_C): $(LEX_FILE)
	$(FLEX) $(LEX_FILE)

$(OUTPUT): $(LEX_C) $(YACC_C)
	$(CC) $(LEX_C) $(YACC_C) symtable.c -o $(OUTPUT)

clean:
	del $(LEX_C) $(YACC_C) $(YACC_H) $(OUTPUT)

