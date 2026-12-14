default rel

global parse_args
global println
global eprintln
global exit
global fail_exit

extern str_null_index
extern strcmp

section .data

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

; Выводит в терминал строку.
; Строка должна быть в сишном стиле
; Принимает:
; RSI - Адрес строки    | char*
println:
    mov rdi, 1
    jmp linux_println

; Выводит в терминал строку.
; Строка должна быть в сишном стиле
; Принимает:
; RSI - Адрес строки    | char*
eprintln:
    mov rdi, 2
    jmp linux_println

linux_println:
    push rdi            ; дескриптор

    mov rdi, rsi
    call str_null_index

    pop rdi

    mov rdx, rax        ; len
    mov rax, 1          ; sys_write
    syscall

    push 10
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall

    add rsp, 8
    ret

; Успешный выход
exit:
    xor rdi, rdi
    mov rax, 60
    syscall

; Неудачное выполнение программы
; Принимает:
; RSI - Адрес строки    | ptr
fail_exit:
    call eprintln
    mov rdi, 1
    mov rax, 60
    syscall