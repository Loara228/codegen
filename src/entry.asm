default rel

global _start

%INCLUDE "codegen.asm"

section .text
_start:
    mov rdi, [rsp]           ; argc
    lea rsi, [rsp + 8]       ; argv
    call parse_args

    jmp exit