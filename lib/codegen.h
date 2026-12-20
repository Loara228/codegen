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
} Args;

typedef struct
{
    Args *result;
    int64_t code;
} ParseArgsResult;

ParseArgsResult parse_args(uint64_t argc, char **argv);

typedef struct
{
    void *ptr;
    uint64_t len;
} FieldsBuf;

typedef struct __attribute__((packed))
{
    const char *name;
    uint64_t len;
    uint8_t type;
} FieldItem;

typedef struct
{
    char *tag; /* brk_ptr_start */
    struct
    {
        FieldItem *ptr;
        uint64_t len;
    } fields; /* FieldsBuf */
    uint32_t tag_len;
    uint8_t reading_tag_flag;
    uint8_t err_code;
} DataParser;

DataParser *parse_data(const char *data);
void free_data_parser(void);


// void write_output_h(...);
// void write_output_c(...);
// void write_output_rs(...);