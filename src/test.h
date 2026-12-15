#pragma once
#include <stdint.h>

#define FILE_NONE 0u
#define FILE_C    (1u << 0)
#define FILE_H    (1u << 1)
#define FILE_RS   (1u << 2)

typedef struct {
    uint8_t     langs;
    uint8_t     padding[7];
    const char *input_path;
    const char *output_path;
} ParseResult;

// RAX:RDX (System V ABI)
typedef struct {
    ParseResult *result;
    int64_t      code;
} ParseOut;

ParseOut parse_args(uint64_t argc, char **argv);
int64_t  parse_result_free(ParseResult *p);