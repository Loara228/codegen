global read_file

CHUNK equ 512

section .text
; Принимает:
; RDI - указатель       | char*
free_file:
    mov rax, SYS_BRK
    syscall
    ret
; Принимает:
; RDI - filename        | char*
; Возвращает:
; RAX - указатель на строку (в куче)
; RDX - код выполнения  | (0 - success, 1 - open failed, 2 - memory,
;                                       3 - read error)
read_file:
    push r12
    push r13
    push r14
    push r15
    
    mov rax, SYS_OPEN
    mov rsi, O_RDONLY
    syscall

    cmp rax, 0
    jl .err_open_failed

    mov r12, rax        ; дескриптор
    mov rdi, 0          ; 0 = получаем адрес кучи
    mov rax, SYS_BRK
    syscall

    mov r13, rax        ; начало буфера в куче
    mov r14, 0          ; size
    mov r15, 0          ; capacity

.read_loop:
    cmp r14, r15
    jb .do_read

    ; расширяем кучу
    add r15, CHUNK
    mov rax, SYS_BRK
    lea rdi, [r13 + r15]
    syscall

    cmp rax, rdi
    jb .err_memory

.do_read:
    mov rax, SYS_READ
    mov rdi, r12
    lea rsi, [r13 + r14]    ; пишем в кучу
    mov rdx, r15
    sub rdx, r14            ; свободно = cap - size
    syscall

    cmp rax, 0
    je .read_done
    jl .err_read

    add r14, rax            ; rax - реально прочитанных байт
    jmp .read_loop

.read_done:
    mov byte [r13 + r14], 0 ; сишное окончание
    mov r15, 0              ; exit code
    ; jmp .close
.close:
    mov rax, SYS_CLOSE
    mov rdi, r12
    syscall

    mov rax, r13            ; char*
    mov rdx, r15            ; exit code
    jmp .return

.err_memory:
    mov r13, 0              ; rax
    mov r15, 2              ; rdx
    jmp .close

.err_read:
    mov r13, 0              ; rax
    mov r15, 3              ; rdx
    jmp .close
    
.err_open_failed:
    mov rax, 0
    mov edx, 1
.return:
    pop r15
    pop r14
    pop r13
    pop r12
    ret

; Выводит в терминал строку.
; Строка должна быть в сишном стиле
; Принимает:
; RSI - Адрес строки    | char*
println:
    mov rdi, STDOUT
    jmp linux_println

; Выводит в терминал строку.
; Строка должна быть в сишном стиле
; Принимает:
; RSI - Адрес строки    | char*
eprintln:
    mov rdi, STDERR
    jmp linux_println

linux_println:
    push rdi            ; дескриптор

    mov rdi, rsi
    call str_null_index

    pop rdi

    mov rdx, rax        ; len
    mov rax, SYS_WRITE
    syscall

    push 10
    mov rsi, rsp
    mov rdx, 1
    mov rax, SYS_WRITE
    syscall

    add rsp, 8
    ret

; Успешный выход
exit:
    xor edi, edi
    mov rax, SYS_EXIT
    syscall

; Неудачное выполнение программы
fail_exit:
    mov rdi, 1
    mov rax, SYS_EXIT
    syscall