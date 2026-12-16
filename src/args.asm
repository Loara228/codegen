global parse_args

struc ParseResult
    .langs       resb 1
    .padding     resb 7
    .input_path  resq 1
    .output_path resq 1
endstruc

section .bss
parse_result_storage: resb ParseResult_size

section .data
; АРГУМЕНТЫ:
    C_ARG   db "--c", 0
    H_ARG   db "--h", 0
    RS_ARG  db "--rs", 0
    INPUT   db "-i", 0
    OUTPUT  db "-o", 0

; ParseResult.langs
    FILE_NONE    equ 0
    FILE_C       equ 1 << 0
    FILE_H       equ 1 << 1
    FILE_RS      equ 1 << 2


section .text
; Принимает:
; RDI - argc            | u64
; RSI - argv            | char**
; Возвращает:
; RAX - указатель на ParseResult (0 при ошибке)
; RDX - код выполнения  | (0 - success, 1 - too few arguments,
;                          2 - unknown argument,
;                          4 - после -i/-o нет значения)
parse_args:
    cmp rdi, 2
    jl .err_few

    push rbx
    push r12
    push r13
    push r14

    lea r12, [rsi + 8]  ; &argv[1]
    lea r13, [rdi - 1]  ; кол-во аргументов без argv[0]
    xor rbx, rbx        ; counter

    
    ; обнуление
    lea r14, [rel parse_result_storage]
    xor eax, eax
    mov rdi, r14
    mov ecx, ParseResult_size
    rep stosb


.loop:
    mov rsi, [r12 + rbx * 8]
    lea rdi, [rel C_ARG]
    call strcmp
    cmp rax, 1
    je .set_c

    lea rdi, [rel H_ARG]
    mov rsi, [r12 + rbx * 8]
    call strcmp
    cmp rax, 1
    je .set_h

    lea rdi, [rel RS_ARG]
    mov rsi, [r12 + rbx * 8]
    call strcmp
    cmp rax, 1
    je .set_rs

    lea rdi, [rel INPUT]
    mov rsi, [r12 + rbx * 8]
    call strcmp
    cmp rax, 1
    je .set_input

    lea rdi, [rel OUTPUT]
    mov rsi, [r12 + rbx * 8]
    call strcmp
    cmp rax, 1
    je .set_output

    jmp .err_unknown

.condition:
    inc rbx
    cmp rbx, r13
    jl .loop

    ; Нужно проверить записаны ли INPUT, OUTPUT
    mov rax, r14
    xor edx, edx                ; code 0
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

.set_c:
    or byte [r14 + ParseResult.langs], FILE_C
    jmp .condition

.set_h:
    or byte [r14 + ParseResult.langs], FILE_H
    jmp .condition

.set_rs:
    or byte [r14 + ParseResult.langs], FILE_RS
    jmp .condition

.set_input:
    inc rbx                     ; next arg
    cmp rbx, r13
    jge .err_no_value
    mov rax, [r12 + rbx * 8]
    mov [r14 + ParseResult.input_path], rax
    jmp .condition

.set_output:
    inc rbx
    cmp rbx, r13
    jge .err_no_value
    mov rax, [r12 + rbx * 8]
    mov [r14 + ParseResult.output_path], rax
    jmp .condition

.err_few:
    xor eax, eax
    mov edx, 1
    ret

.err_unknown:
    mov ebx, 2
    jmp .cleanup

.err_no_value:
    mov ebx, 4

.cleanup:
    xor eax, eax
    mov edx, ebx
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

.err_alloc:                     ; mmap failed
    xor eax, eax
    mov edx, 3
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
