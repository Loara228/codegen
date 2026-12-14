struc ParseResult
    .langs          resb    1
    .input_path     resq    1
    .output_path    resq    1
endstruc

; Флаги для аргументов
FILE_NONE    equ 0
FILE_C       equ 1 << 0
FILE_H       equ 1 << 1
FILE_RS      equ 1 << 2

section .bss
    result: resb ParseResult_size

section .data
; АРГУМЕНТЫ:
    C_ARG db "-c", 0
    H_ARG db "-h", 0
    RS_ARG db "-rs", 0

; ОШИБКИ:
    err1_msg db "too few arguments", 0
    err2_msg db "unknown argument", 0

section .text
; Принимает:
; RDI - argc            | u64
; RSI - argv            | char**
; Возвращает:
; Указатель на структуру ParseResult
parse_args:
    cmp rdi, 2
    jl .err1

    push rbx
    push r12
    push r13

    lea r12, [rsi + 8]  ; &argv[1]
    lea r13, [rdi - 1]  ; argc
    xor rbx, rbx        ; counter

.loop:
    mov rsi, [r12 + rbx * 8]
    mov rdi, C_ARG
    call strcmp
    cmp rax, 1
    je .set_c

    mov rdi, H_ARG
    mov rsi, [r12 + rbx * 8]
    call strcmp
    cmp rax, 1
    je .set_h

    mov rdi, RS_ARG
    mov rsi, [r12 + rbx * 8]
    call strcmp
    cmp rax, 1
    je .set_rs

    jmp .err2

.condition:
    inc rbx
    cmp rbx, r13
    jl .loop

    pop r13
    pop r12
    pop rbx
    mov rax, result
    ret

.set_c:
    or byte [result + ParseResult.langs], FILE_C
    jmp .condition

.set_h:
    or byte [result + ParseResult.langs], FILE_H
    jmp .condition

.set_rs:
    or byte [result + ParseResult.langs], FILE_RS
    jmp .condition

.err1:
    mov rsi, err1_msg
    call eprintln
    jmp fail_exit

.err2:
    mov rsi, err2_msg
    call eprintln
    jmp fail_exit