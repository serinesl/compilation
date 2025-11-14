#ifndef TYPES_H
#define TYPES_H

typedef struct {
    int type;       // TYPE_INT / TYPE_FLOAT / TYPE_BOOL
    int int_val;
    float float_val;
    int bool_val;
} ExprInfo;

#endif
