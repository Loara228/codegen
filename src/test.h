#pragma once
#include <stdint.h>

#define FILE_NONE 0u
#define FILE_C (1u << 0)
#define FILE_H (1u << 1)
#define FILE_RS (1u << 2)

typedef struct
{
    uint8_t langs;
    uint8_t _pad[7];
    const char *input_path;
    const char *output_path;
} ParseArgsOut;

// RAX:RDX (System V ABI)
typedef struct
{
    ParseArgsOut *result;
    int64_t code;
} ArgsOut;

ArgsOut parse_args(uint64_t argc, char **argv);

typedef struct
{
    void *ptr;
    uint32_t len;
    uint32_t cap;
} FieldsVec;

typedef struct
{
    void *brk_ptr_start;
    FieldsVec fields;
    uint32_t tag_len;
    uint8_t reading_tag_flag;
    uint8_t err_code;
    uint8_t _pad[2];
} DataParser;

DataParser* parse_data(uintptr_t data);