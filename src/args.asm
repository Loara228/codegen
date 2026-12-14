global parse_args

section .bss
    result: resb ParseResult_size

section .data
; АРГУМЕНТЫ:
    C_ARG db "-c", 0
    H_ARG db "-h", 0
    RS_ARG db "-rs", 0

section .text
; Принимает:
; RDI - argc            | u64
; RSI - argv            | char**
; RDX - parse result    | ParseResult*
; Возвращает:
; Код выполнения        | i16 (0 - success, 1 - too few arguments, 2 - unknown argument, 3 - ParseResult is null)
parse_args:
    cmp rdi, 2
    jl .err1

    test rdx, rdx
    jz .err3

    mov byte [rdx + ParseResult.langs], 0
    mov qword [rdx + ParseResult.input_path], 0
    mov qword [rdx + ParseResult.output_path], 0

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
    mov rax, 0
    ret

.set_c:
    or byte [rdx + ParseResult.langs], FILE_C
    jmp .condition

.set_h:
    or byte [rdx + ParseResult.langs], FILE_H
    jmp .condition

.set_rs:
    or byte [rdx + ParseResult.langs], FILE_RS
    jmp .condition

.err1:
    mov rax, 1
    ret

.err2:
    pop r13
    pop r12
    pop rbx
    mov rax, 2
    ret

.err3:
    mov rax, 3
    ret