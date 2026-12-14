default rel

global _start

%INCLUDE "codegen.asm"

section .bss
parse_result: resb ParseResult_size

section .text
_start:
    mov rdi, [rsp]           ; argc
    lea rsi, [rsp + 8]       ; argv
    lea rdx, [parse_result]
    call parse_args

    jmp exit