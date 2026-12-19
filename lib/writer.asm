
global write_output_c

MODE equ 0644o ; rw-r--r--
NL equ 0xA
TAB equ 0x9
QUOTE equ 0x22

section .rodata
c_start db "#include ", QUOTE, "binary_formatter.h", QUOTE, NL, NL, 0

c_frag_ser_1 db "unsigned char *ser_", 0
; tag (lowercase)
c_frag_ser_2 db "_packet(const ", 0
; tag
c_frag_ser_3 db "Packet *pk, size_t *out_size)", NL, '{', NL, TAB, "if (out_size == NULL)", NL, TAB, TAB, "return NULL;", NL, TAB, "*out_size = 0;", NL, TAB, "if (pk == NULL)", NL, TAB, TAB, "return NULL;", NL, NL, TAB, "Writer w = writer_new();", NL, TAB, "w_tag(&w, ", 0
; tag (uppercase)
c_frag_ser_4 db "_PACKET_TAG);", NL, TAB, 0
; w_fields
c_frag_ser_5 db "return w_finish(&w, out_size);", NL, '}', 0

c_frag_de_1 db "int de_", NL, 0
; tag (lowercase)
c_frag_de_2 db "_packet(const unsigned char *data, size_t len, ", 0
; tag
c_frag_de_3 db "Packet *pk)", NL, '{', NL, TAB, "if (pk == NULL)", NL, TAB, TAB, "return -1;", NL, TAB, "memset(pk, 0, sizeof *pk);", NL, TAB, "if (data == NULL)", NL, TAB, TAB, "return -1;", NL, NL, TAB, "Reader r = reader_new(data, len);", " r_tag(&r, GREETINGS_", 0
; tag (uppercase)
c_frag_de_4 db "_TAG);", 0
; r_fields
c_frag_de_5 db NL, NL, TAB, "if (r.error || r.pos != r.size)", NL, TAB, '{', NL, TAB, TAB, "free_", 0
; tag (lowercase)
c_frag_de_6 db "_packet(pk);", NL, TAB, TAB, "return -1;", NL, TAB, '}', NL, TAB, "return 0;", NL, '}', 0

; ; C TYPES:
; c_unkn  db "UNKNOWN_TYPE", 0
; c_u8    db "uint8_t", 0
; c_u16   db "uint16_t", 0
; c_u32   db "uint32_t", 0

; section .data
; type_names_c:
;     dq c_u8
;     dq c_u16
;     dq c_u32

c_rw_type_u8:    db "u8", 0
c_rw_type_u16:   db "u16", 0
c_rw_type_u32:   db "u32", 0
c_rw_type_u64:   db "u64", 0
c_rw_type_i8:    db "i8", 0
c_rw_type_i16:   db "i16", 0
c_rw_type_i32:   db "i32", 0
c_rw_type_i64:   db "i64", 0
c_rw_type_f32:   db "f32", 0
c_rw_type_f64:   db "f64", 0
c_rw_type_str:   db "str", 0
c_rw_type_data:  db "data", 0

c_rw_type_names:
    dq c_rw_type_u8, c_rw_type_u16, c_rw_type_u32, c_rw_type_u64
    dq c_rw_type_i8, c_rw_type_i16, c_rw_type_i32, c_rw_type_i64
    dq c_rw_type_f32, c_rw_type_f64, c_rw_type_str, c_rw_type_data
; C_RW_TYPE_COUNT equ ($ - type_names) / 8

c_frag_w_1 db "w_", 0
; field type
c_frag_w_2 db "(&w, pk->", 0
; field name
c_frag_w_3 db ");", NL, TAB, 0

c_frag_r_1 db "r_", 0
; field type
c_frag_r_2 db "(&r, &pk->", 0
; field name
c_frag_r_3 db ");", NL, TAB, 0

section .text

; Принимает:
; RDI - filename | char*
; RSI - DataParser*
; Возвращает:
; RAX - код ошибки (0 - success, 1 - failed to open)
write_output_c:
    ; init c types

    push r15
    push r14
    push r13
    push r12
    mov r15, rsi    ; DataParser*

    call create_file
    test rax, rax
    js .err_open
    mov r8, rax     ; fd

    mov rsi, c_start
    call write_to_file

    mov rsi, c_frag_ser_1
    call write_to_file

    mov rsi, [r15]  ; brk_ptr_start
    call write_to_file_lower

    mov rsi, c_frag_ser_2
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, c_frag_ser_3
    call write_to_file

    mov rsi, [r15]
    call write_to_file_upper

    mov rsi, c_frag_ser_4
    call write_to_file

    ; fields
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .fields_done

.write_fields_loop:

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    mov rsi, c_frag_w_1
    call write_to_file

    lea rsi, [rel c_rw_type_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

    mov rsi, c_frag_w_2
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]    ; там же len, но + 8
    mov rdx, [rax + r14 + 8]
    call write_to_file_n

    mov rsi, c_frag_w_3
    call write_to_file

.next_field:
    inc r9
    cmp r9, r13
    jb .write_fields_loop

.fields_done:
    mov rsi, c_frag_de_5
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, c_frag_de_6
    call write_to_file

    mov rax, SYS_CLOSE
    mov rdi, r8
    syscall

    xor eax, eax
    pop r12
    pop r13
    pop r14
    pop r15
    ret
.err_open:
    mov eax, 1
    pop r12
    pop r13
    pop r14
    pop r15
    ret

write_output_h:
write_output_rs:
