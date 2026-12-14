default rel

global _start

extern parse_args
extern println
extern exit
extern fail_exit

section .text
_start:
    mov rdi, [rsp]           ; argc
    lea rsi, [rsp + 8]       ; argv
    call parse_args

    jmp exit
