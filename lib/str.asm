global str_null_index

section .text
; Поиск нулевого байта в строке.
; Не меняет регистры
; Принимает:
; RDI - адрес строки
; Возвращает:
; RAX - индекс 
str_null_index:
    push rdi

    xor al, al
    mov rcx, -1 ; счетчик на максимум
    cld
    repne scasb
    mov rax, rdi
    pop rdi
    sub rax, rdi
    dec rax
    ret

; Принимает: 
; RSI - адрес строки 1
; RDI - адрес строки 2
; Возвращает:
; RAX - 1 если равны, 0 если не равны
strcmp:
    cld
.loop:
    lodsb                   ; Загружаем байт из [RSI] в AL и сдвигаем RSI
    scasb                   ; Сравниваем AL с байтом из [RDI] и сдвигаем RDI
    jne .not_equal          ; Если байты разные (включая случай, где одна строка кончилась, а вторая нет) — выход
    test al, al             ; Проверяем, не достигли ли мы конца строки ('\0')
    jnz .loop               ; Если не конец — читаем следующий байт

    mov rax, 1
    ret

.not_equal:
    xor rax, rax
    ret

; Принимает:
; RDI - src | char*
; RSI - dest | char*
; Возвращает:
; RAX - входной RSI
strcpy:
    mov     rax, rdi        ; сохранить адрес назначения

.copy:
    mov     dl, [rsi]       ; прочитать байт источника
    mov     [rdi], dl       ; записать в назначение
    inc     rsi
    inc     rdi
    test    dl, dl
    jnz     .copy           ; остановиться после копирования нуля
    ret

; Принимает:
; RDI - dest | char*
; RSI - src  | char*
; RDX - количество байт
; Возвращает:
; RAX - исходный адрес dest
strncpy_n:
    mov     rax, rdi        ; сохранить исходный адрес назначения
    test    rdx, rdx
    jz      .done           ; нулевое количество — ничего не копировать

.copy:
    mov     r8b, [rsi]      ; прочитать байт источника
    mov     [rdi], r8b      ; записать в назначение
    inc     rsi
    inc     rdi
    dec     rdx
    jnz     .copy

.done:
    ret