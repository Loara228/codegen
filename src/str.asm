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

; strcmp:
;     call str_null_index 

;     mov rdx, rax

;     push rdi
;     mov rdi, rsi
;     call str_null_index
;     pop rdi

;     cmp rdx, rax            ; длина строки
;     jne .not_equal

;     mov rcx, rax
;     inc rcx                 ; от пустых строк
;     cld
;     repe cmpsb
;     jne .not_equal

;     mov rax, 1
;     ret

; .not_equal:
;     xor rax, rax
;     ret
