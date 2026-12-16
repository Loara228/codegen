; struc Vec
;     .ptr    resq 1
;     .len    resd 1
;     .cap    resd 1
; endstruc

; section .bss
;     vec: resb Vec_size

global parse_tag

section .text

; ParseTagOut parse_tag(char* data);
; Принимает:
; RDI - char* data (регистр сохраняется)
; Возвращает:
; RAX - start_index (индекс первого символа внутри тега)
; RDX - len (длина тега)
; Если тег не найден: RAX = 0, RDX = 0
parse_tag:
    push rdi                ; [rsp + 8]
    push r15

    mov sil, '@'
    call find_simbol
    test rax, rax
    jz .err_tag_missed
    mov r15, rax

    lea rdi, [rax + 1]
    mov sil, '@'
    call find_simbol
    test rax, rax
    jz .err_tag_missed

    lea rdx, [rax - 1]
    sub rdx, r15

    lea rax, [r15 + 1]
    sub rax, [rsp + 8]

    pop r15
    pop rdi
    ret

.err_tag_missed:
    xor eax, eax
    xor edx, edx
    pop r15
    pop rdi
    ret

; Двигаем указатель до реальных данных
; Скипаем пробелы, переносы, табуляцию
; RDI - адрес строки (его двигаем)
move_to_data:
    mov al, [rdi]

    test al, al         ; nul
    jz .done

    cmp al, 0x20        ; пробел
    je .skip
    cmp al, 0x0A        ; LF
    je .skip
    cmp al, 0x09        ; табуляция
    je .skip

    jmp .done

.skip:
    inc rdi
    jmp move_to_data

.done:
    ret

; Принимает:
; RDI - адрес строки | char*
; SIL - символ (rsi little)
; Возвращает
; RAX - указатель на символ. Либо 0, если симвл не найден
find_simbol:
    push rdi

    call str_null_index
    mov rcx, rax
    test rcx, rcx
    jz .not_found

    mov al, sil
    cld
    repne scasb
    jnz .not_found

    lea rax, [rdi - 1]
    pop rdi
    ret
.not_found:
    xor eax, eax
    pop rdi
    ret