#include <stdint.h>
#include <stdio.h>

typedef struct
{
    uint8_t langs;
    uint8_t padding[7];
    const char *input_path;
    const char *output_path;
} ParseResult;

enum
{
    FILE_NONE = 0,
    FILE_C = 1 << 0,
    FILE_H = 1 << 1,
    FILE_RS = 1 << 2
};

extern int parse_args(uint64_t argc, char **argv, ParseResult *out);

int main(int argc, char **argv)
{
    ParseResult parse_result = {0};
    uint16_t code = parse_args(argc, argv, &parse_result);
    if (!code)
        printf("langs: %u\n", parse_result.langs);
    else if (code == 1)
        printf("too few arguments\n");
    else if (code == 2)
        printf("unknown argument\n");
    else if (code == 3)
        printf("ParseResult is null\n");
    else
        printf("unknown error code: %u\n", code);
    return 0;
}