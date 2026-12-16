#pragma once
#include <stdint.h>

#define FILE_NONE 0u
#define FILE_C    (1u << 0)
#define FILE_H    (1u << 1)
#define FILE_RS   (1u << 2)

typedef struct {
    uint8_t     langs;
    uint8_t     _pad[7];
    const char *input_path;
    const char *output_path;
} ParseArgsOut;

// RAX:RDX (System V ABI)
typedef struct {
    ParseArgsOut *result;
    int64_t      code;
} ArgsOut;

ArgsOut parse_args(uint64_t argc, char **argv);

typedef struct {
    uint64_t start_index;
    uint64_t len;
} ParseTagOut;

ParseTagOut parse_tag(char* data);