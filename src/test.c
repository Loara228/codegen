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

    char* data = " a@my_tag@ \n\t\n field1:str, \t\n\tfield2:str,";
    DataParser* parser = parse_data(data);
    
    printf("parser: %p\n", parser);
    printf("err_code: %u\n", parser->err_code);
    printf("tag: %s\n", parser->tag);
    printf("tag len: %u\n", parser->tag_len);

    char*    item = (char*)parser->fields.ptr;
    char*    name = *(char**)item;
    uint64_t len  = *(uint64_t*)(item + 8);
    uint8_t  type = *(uint8_t*)(item + 16);

    printf("fields: %lu\n", parser->fields.len);
    printf("field1 name: %.*s (len %lu, type %u)\n", (int)len, name, len, type);

    return 0;
}