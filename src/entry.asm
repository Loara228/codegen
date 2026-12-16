default rel

global _start

%INCLUDE "codegen.asm"

section .rodata
; error messages:
    err_msg_0 db "parse_args: unknown error", 0
    err_msg_1 db "parse_args: too few arguments", 0
    err_msg_2 db "parse_args: unknown argument", 0
    err_msg_3 db "parse_args: mmap failed", 0
    err_msg_4 db "parse_args: missing value after -i/-o", 0

    err_msg_5 db "-i & -o args is required", 0

    err_msg_6 db "read_file: unknown error", 0
    err_msg_7 db "read_file: failed to open file", 0
    err_msg_8 db "read_file: memory error", 0
    err_msg_9 db "read_file: read error", 0

section .text
_start:
    mov rdi, [rsp]           ; argc
    lea rsi, [rsp + 8]       ; argv
    call parse_args

    test rdx, rdx           ; code
    jnz parse_args_error

    mov r12, rax            ; ParseResult*
    mov rax, [r12 + ParseResult.input_path]
    mov rsi, [r12 + ParseResult.output_path]

    test rax, rax
    jz err_missing_required_args
    test rsi, rsi
    jz err_missing_required_args

    mov rdi, [r12 + ParseResult.input_path]
    call read_file
    test rax, rax
    jz read_file_error

    push rax                ; input*

    mov rsi, rax
    call println

    pop rdi                 ; input*
    call free_file

    mov rdi, [r12]
    call parse_result_free
    jmp exit

read_file_error:
    cmp rdx, 1
    jz .err7
    cmp rdx, 2
    jz .err8
    cmp rdx, 3
    jz .err9

    lea rsi, [err_msg_6]
    call eprintln
    jmp fail_exit


.err7:
    lea rsi, [err_msg_7]
    jmp .exit
.err8:
    lea rsi, [err_msg_8]
    jmp .exit
.err9:
    lea rsi, [err_msg_9]
    jmp .exit
.exit:
    call eprintln
    jmp fail_exit

parse_args_error:
    cmp rdx, 1
    jz .err1
    cmp rdx, 2
    jz .err2
    cmp rdx, 3
    jz .err3
    cmp rdx, 4
    jz .err4
    lea rsi, [err_msg_0]
    call eprintln
    jmp fail_exit

.err1:
    lea rsi, [err_msg_1]
    jmp .exit
.err2:
    lea rsi, [err_msg_2]
    jmp .exit
.err3:
    lea rsi, [err_msg_3]
    jmp .exit
.err4:
    lea rsi, [err_msg_4]
    jmp .exit
.exit:
    call eprintln
    jmp fail_exit

err_missing_required_args:
    mov rdi, r12
    call parse_result_free
    lea rsi, [err_msg_5]
    call eprintln
    jmp fail_exit