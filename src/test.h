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
} ParseResult;

// RAX:RDX (System V ABI)
typedef struct {
    ParseResult *result;
    int64_t      code;
} ParseOut;

ParseOut parse_args(uint64_t argc, char **argv);
int64_t  parse_result_free(ParseResult *p);

// Плохая идея использовать, ибо чтение с выделением от brk.
// Так что с памятью будут траблы. Да и вообще мб всё сломается
//
// Но если что вот пример:
// 
// typedef struct {
//     char* rax;
//     uint32_t rdx;
//     uint8_t _pad[4];
// } ReadFileResult;

// ReadFileResult read_file(char* filename);