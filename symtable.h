#ifndef SYMTABLE_H
#define SYMTABLE_H

typedef enum {TYPE_INT, TYPE_FLOAT, TYPE_BOOL, TYPE_ERROR} Type;

typedef struct SymEntry {
    char *name;
    Type type;
    int is_const;
    struct SymEntry *next;
} SymEntry;

void symtable_init(void);
SymEntry* symtable_find(const char *name);
int symtable_insert(const char *name, Type type, int is_const);
void symtable_free_all(void);

#endif
