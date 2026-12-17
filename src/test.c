#include <stdio.h>
#include "test.h"

static const char *err_str(int64_t code) {
    switch (code) {
    case 1:  return "too few arguments";
    case 2:  return "unknown argument";
    case 4:  return "missing value after -i/-o";
    default: return "unknown error";
    }
}

int main(int argc, char **argv) {

    ArgsOut out = parse_args((uint64_t)argc, argv);

    if (out.code != 0) {
        fprintf(stderr, "error %ld: %s\n", (long)out.code, err_str(out.code));
        return 1;
    }

    ParseArgsOut *res = out.result;

    printf("C:  %s\n", (res->langs & FILE_C)  ? "yes" : "no");
    printf("H:  %s\n", (res->langs & FILE_H)  ? "yes" : "no");
    printf("RS: %s\n", (res->langs & FILE_RS) ? "yes" : "no");
    printf("input:  %s\n", res->input_path  ? res->input_path  : "(none)");
    printf("output: %s\n", res->output_path ? res->output_path : "(none)");

    if (!res->input_path || !res->output_path)
        printf("-i & -o args is required\n");

    char* data = " a@my_tag@ \n\t\n field1:u32, \t\n\tfield2:str,";
    DataParser* parser = parse_data((uintptr_t)data);
    printf("parser: %p\n", parser);
    printf("err_code: %u\n", parser->err_code);
    printf("tag: %s\n", parser->brk_ptr_start);
    printf("tag len: %u\n", parser->tag_len);

    return 0;
}