global parse_data
global free_data_parser

FIELD_ITEM_SIZE equ 17          ; name (8) + len (8) + type (1)

ERR_ALLOC   equ 1
ERR_TAG     equ 2               ; тег не найден
ERR_SYNTAX  equ 3               ; нет имени, ':' или ','
ERR_TYPE    equ 4               ; неизвестный тип

struc FieldsBuf
    .ptr:               resq 1  ; Указатель на массив полей
    .len:               resq 1  ; Число полей
endstruc

struc DataParser
    .brk_ptr_start:     resq 1  ; Начало памяти, здесь же лежит тег + nul
    .fields:            resb FieldsBuf_size
    .tag_len:           resd 1
    .reading_tag_flag:  resb 1  ; unused
    .err_code:          resb 1
endstruc

section .rodata
; код типа = индекс в таблице + 1
type_names:     dd 'u8', 'u16', 'u32', 'u64', 'i8', 'i16', 'i32', 'i64', 'f32', 'f64', 'str', 'data'
TYPE_COUNT      equ ($ - type_names) / 4

section .bss
    data_parser: resb DataParser_size

section .text

; DataParser* parse_data(const char* data);
parse_data:
    push rbx
    mov rbx, rdi

    call free_data_parser

    mov rdi, rbx
    call parse_tag
    test rax, rax
    jz .err_tag

    lea rbx, [rax + rdx + 1]
    mov rdi, rax
    mov rsi, rdx
    call copy_tag
    test rax, rax
    jnz .done

.next_field:
    mov rdi, rbx
    call move_to_data
    cmp byte [rax], 0
    je .done

    mov rdi, rax
    call parse_field
    test rax, rax
    jz .done
    mov rbx, rax

    mov edi, ecx
    call FieldsVec_push
    test rax, rax
    jz .next_field

.done:
    lea rax, [data_parser]
    pop rbx
    ret

.err_tag:
    mov byte [data_parser + DataParser.err_code], ERR_TAG
    jmp .done

; Вход:  RDI - строка
; Выход: RAX - начало тега (0 = не найден), RDX - длина
parse_tag:
    mov sil, '@'
    call find_simbol
    test rax, rax
    jz .fail
    lea r8, [rax + 1]

    mov rdi, r8
    call find_simbol
    test rax, rax
    jz .fail

    mov rdx, rax
    sub rdx, r8
    jz .fail
    mov rax, r8
    ret
.fail:
    xor eax, eax
    ret

; Вход:  RDI - начало тега, RSI - длина
; Выход: RAX = 0 успех, -1 ошибка
copy_tag:
    mov r8, rdi
    mov r9, rsi

    xor edi, edi
    mov eax, SYS_BRK
    syscall
    mov r10, rax

    lea rdi, [rax + r9 + 1]
    mov eax, SYS_BRK
    syscall
    cmp rax, rdi
    jne .alloc_error

    mov [data_parser + DataParser.brk_ptr_start], r10
    mov [data_parser + DataParser.tag_len], r9d

    mov rdi, r10
    mov rsi, r8
    mov rcx, r9
    rep movsb
    mov byte [rdi], 0
    xor eax, eax
    ret

.alloc_error:
    mov byte [data_parser + DataParser.err_code], ERR_ALLOC
    mov rax, -1
    ret

; Разбирает одно поле "имя : тип ,"
; Вход:  RDI - первый символ имени
; Выход: RAX - позиция после поля (0 = ошибка)
;        RSI - имя, RDX - длина имени, ECX - тип
parse_field:
    mov r8, rdi

.name:
    mov al, [rdi]
    call is_delimiter
    je .name_end
    inc rdi
    jmp .name
.name_end:
    mov r9, rdi
    sub r9, r8
    jz .syntax

    call move_to_data
    cmp byte [rdi], ':'
    jne .syntax
    inc rdi
    call move_to_data

    xor edx, edx
    xor ecx, ecx
.type:
    mov al, [rdi]
    call is_delimiter
    je .type_end
    cmp ecx, 32
    jae .bad_type
    movzx eax, al
    shl eax, cl
    or edx, eax
    add ecx, 8
    inc rdi
    jmp .type

.type_end:
    lea rax, [type_names]
    xor ecx, ecx
.lookup:
    cmp edx, [rax + rcx*4]
    je .found
    inc ecx
    cmp ecx, TYPE_COUNT
    jb .lookup
    jmp .bad_type

.found:
    inc ecx
    call move_to_data
    cmp byte [rdi], 0
    je .ok
    cmp byte [rdi], ','
    jne .syntax
    inc rdi
.ok:
    mov rax, rdi
    mov rsi, r8
    mov rdx, r9
    ret

.bad_type:
    mov byte [data_parser + DataParser.err_code], ERR_TYPE
    xor eax, eax
    ret
.syntax:
    mov byte [data_parser + DataParser.err_code], ERR_SYNTAX
    xor eax, eax
    ret

; Вход:  DIL - тип, RSI - имя (без nul), RDX - длина имени
; Выход: RAX = 0 успех, -1 ошибка
FieldsVec_push:
    mov r8d, edi

    xor edi, edi
    mov eax, SYS_BRK
    syscall
    mov r10, rax

    lea rdi, [rax + FIELD_ITEM_SIZE]
    mov eax, SYS_BRK
    syscall
    cmp rax, rdi
    jne .alloc_error

    cmp qword [data_parser + DataParser.fields + FieldsBuf.len], 0
    jne .write_item
    mov [data_parser + DataParser.fields + FieldsBuf.ptr], r10

.write_item:
    mov [r10], rsi
    mov [r10 + 8], rdx
    mov [r10 + 16], r8b
    inc qword [data_parser + DataParser.fields + FieldsBuf.len]
    xor eax, eax
    ret

.alloc_error:
    mov byte [data_parser + DataParser.err_code], ERR_ALLOC
    mov rax, -1
    ret

; void free_data_parser(void);
; Сдвигает brk назад, только если после наших данных никто ничего не выделял
; (иначе можно отрезать память malloc). Структуру обнуляет всегда.
free_data_parser:
    mov r8, [data_parser + DataParser.brk_ptr_start]
    test r8, r8
    jz .clear

    mov eax, [data_parser + DataParser.tag_len]
    lea r9, [r8 + rax + 1]
    imul rax, [data_parser + DataParser.fields + FieldsBuf.len], FIELD_ITEM_SIZE
    add r9, rax                 ; конец наших данных

    xor edi, edi
    mov eax, SYS_BRK
    syscall
    cmp rax, r9
    jne .clear

    mov rdi, r8
    mov eax, SYS_BRK
    syscall

.clear:
    lea rdi, [data_parser]
    xor eax, eax
    mov ecx, DataParser_size
    rep stosb
    ret

move_to_data:
    mov al, [rdi]
    cmp al, ' '
    je .skip
    cmp al, 0x09
    je .skip
    cmp al, 0x0A
    je .skip
    cmp al, 0x0D
    je .skip
    mov rax, rdi
    ret
.skip:
    inc rdi
    jmp move_to_data

; ZF = 1, если символ в AL завершает слово
is_delimiter:
    test al, al
    jz .ret
    cmp al, ':'
    je .ret
    cmp al, ','
    je .ret
    cmp al, ' '
    je .ret
    cmp al, 0x09
    je .ret
    cmp al, 0x0A
    je .ret
    cmp al, 0x0D
.ret:
    ret


; Принимает:
; RDI - адрес строки | char*
; SIL - символ (rsi little)
; Возвращает
; RAX - указатель на символ. Либо 0, если симвл не найден
find_simbol:
    mov al, [rdi]
    cmp al, sil
    je .found
    inc rdi
    test al, al
    jnz find_simbol
    xor eax, eax
    ret
.found:
    mov rax, rdi
    ret