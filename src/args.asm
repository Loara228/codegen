; АРГУМЕНТЫ:
C_ARG db "-c"
H_ARG db "-h"
RS_ARG db "-rs"

; ОШИБКИ:
err1 db "too few arguments"

; Флаги для аргументов
OUTPUT_FILE_NONE    equ 0
OUTPUT_FILE_C       equ 1 << 0
OUTPUT_FILE_H       equ 1 << 1
OUTPUT_FILE_RS      equ 1 << 2

section .text
; Принимает:
; RDI - argc            | u64
; RSI - argv            | char**
; Возвращает:
; Указатель на структуру result (lang flags, ptr input file) (todo)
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

    ; todo: сравнить аргументы с константами, вывод если 
    call strcmp
    call println

    inc rbx
    cmp rbx, r13
    jl .loop

    pop r13
    pop r12
    pop rbx
    ret

.err1:
    mov rsi, err1
    jmp fail_exit