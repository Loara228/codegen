global parse_data

; 16 bytes
struc FieldsVec
    .ptr                resq 1  ; Указатель на содержимое
    .len                resd 1  ; Число записанных данных
    .cap                resd 1  ; Capacity
endstruc

struc DataParser
    .brk_ptr_start:     resq 1  ; Начальный указатель памяти выделенный __x64_sys_brk
                                ; По этому адресу так же хранится указатель на tag
                                ; Его размер - tag_len + 1 (с нулевым байтом)
    .fields:            resb FieldsVec_size
    .tag_len:           resd 1
    .reading_tag_flag:  resb 1  ; Сейчас мы читаем имя структуры, а не содержимое
    .err_code:          resb 1  ; Код ошибки
endstruc

; err_code: 0 - success, 1 - alloc error, tag not found

section .bss
    data_parser: resb DataParser_size

section .text
; Принимает:
; RDI - char* data
; Возвращает:
; RAX: DataParser*  | ptr
parse_data:
    push rbx
    mov rbx, rdi

    call clear_data_parser

    mov rdi, rbx
    call parse_tag

    test rdx, rdx
    jz .err_tag

    lea rdi, [rbx + rax]
    mov rsi, rdx
    call copy_tag

    lea rax, [rel data_parser]
    pop rbx
    ret

.err_tag:
    lea rax, [rel data_parser]
    mov byte [rel data_parser + DataParser.err_code], 2
    pop rbx
    ret

; Выделяет память, записывает туда тег.
; Принимает:
; RDI - char* tag
; RSI - tag len (без нулевого байта)
copy_tag:
    push rbx
    
    mov rbx, rdi            ; src
    mov r8, rsi             ; len

    mov rax, SYS_BRK
    xor edi, edi
    syscall
    mov r10, rax            ; начало выделяемой памяти

    lea rdi, [r10 + r8 + 1] ; brk: tag + nul
    mov rax, SYS_BRK
    syscall

    cmp rax, rdi
    jne .alloc_error

    mov qword [rel data_parser + DataParser.tag_len], r8
    mov qword [rel data_parser + DataParser.brk_ptr_start], r10
    mov byte [r10 + r8], 0

    mov rdi, r10            ; dest
    mov rsi, rbx            ; src
    mov rdx, r8             ; len
    call strncpy_n

    pop rbx
    ret

.alloc_error:
    mov byte [rel data_parser + DataParser.err_code], 1
    pop rbx
    ret

; Обнуление структуры
; Функция уже знает адрес структуры
; todo: if brk_ptr not nul then free_data_parser
clear_data_parser:
    lea rdi, [rel data_parser]
    xor eax, eax
    mov ecx, DataParser_size
    cld
    rep stosb
    ret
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

; Принимает:
; RDI - адрес строки (первого символа поля)
; Возвращает:
; RAX - индекс символа ':',
; RDX - индекс символа ',',
parse_field:
    push r15

    mov sil, ':'
    call find_simbol
    test rax, rax
    jz .splitter_is_missing
    mov r15, rax

    mov sil, ','
    call find_simbol
    test rax, rax
    jz .end_is_missing

    mov rdx, rax
    mov rax, r15

    pop r15
    ret

.splitter_is_missing:
    pop r15
    ret

.end_is_missing:
    pop r15
    ret

; Двигаем указатель до реальных данных
; Скипаем пробелы, переносы, табуляцию
; Принимает:
; RDI - адрес строки. Регистр не сохраняется
; Возвращает
; Для сишного кода еще возвращаем указатель в rax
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
    mov rax, rdi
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