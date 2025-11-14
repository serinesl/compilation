#include "symtable.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

#define HTSIZE 211

static SymEntry *htable[HTSIZE];

static unsigned hash(const char *s) {
    unsigned h = 0;
    while(*s) h = (h<<5) + h + (unsigned)(*s++);
    return h % HTSIZE;
}

void symtable_init(void) {
    for (int i=0;i<HTSIZE;i++) htable[i]=NULL;
}

SymEntry* symtable_find(const char *name) {
    unsigned h = hash(name);
    SymEntry *e = htable[h];
    while (e) {
        if (strcmp(e->name, name)==0) return e;
        e = e->next;
    }
    return NULL;
}

/* returns 0 on success, -1 on duplicate */
int symtable_insert(const char *name, Type type, int is_const) {
    if (symtable_find(name)) return -1;
    unsigned h = hash(name);
    SymEntry *e = malloc(sizeof(SymEntry));
    e->name = strdup(name);
    e->type = type;
    e->is_const = is_const;
    e->next = htable[h];
    htable[h] = e;
    return 0;
}

void symtable_free_all(void) {
    for (int i=0;i<HTSIZE;i++) {
        SymEntry *e = htable[i];
        while (e) {
            SymEntry *n = e->next;
            free(e->name);
            free(e);
            e = n;
        }
        htable[i] = NULL;
    }
}
