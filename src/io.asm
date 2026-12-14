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