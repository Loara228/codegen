
global write_output_c
global write_output_h
global write_output_rs

NL equ 0xA
TAB equ 0x9
QUOTE equ 0x22

section .rodata
c_start db NL, "// С SECTION:", NL, "#include ", QUOTE, "binary_formatter.h", QUOTE, NL, NL, 0

c_frag_ser_1 db "unsigned char *ser_", 0
; tag (lowercase)
c_frag_ser_2 db "_packet(const ", 0
; tag
c_frag_ser_3 db "Packet *pk, size_t *out_size)", NL, '{', NL, TAB, "if (out_size == NULL)", NL, TAB, TAB, "return NULL;", NL, TAB, "*out_size = 0;", NL, TAB, "if (pk == NULL)", NL, TAB, TAB, "return NULL;", NL, NL, TAB, "Writer w = writer_new();", NL, TAB, "w_tag(&w, ", 0
; tag (uppercase)
c_frag_ser_4 db "_PACKET_TAG);", NL, TAB, 0
; w_fields
c_frag_ser_5 db "return w_finish(&w, out_size);", NL, '}', NL, NL, 0

c_frag_free_1 db "void free_", 0
; tag lowercase
c_frag_free_2 db "_packet(", 0
; tag
c_frag_free_3 db "Packet *pk)", NL, '{', NL, TAB, "if (pk == NULL)", NL, TAB, TAB, "return;", 0
; free, если type == str or tag; ptr = NULL
c_frag_free_4 db NL, '}', NL, NL, 0


c_frag_de_1 db "int de_", 0
; tag (lowercase)
c_frag_de_2 db "_packet(const unsigned char *data, size_t len, ", 0
; tag
c_frag_de_3 db "Packet *pk)", NL, '{', NL, TAB, "if (pk == NULL)", NL, TAB, TAB, "return -1;", NL, TAB, "memset(pk, 0, sizeof *pk);", NL, TAB, "if (data == NULL)", NL, TAB, TAB, "return -1;", NL, NL, TAB, "Reader r = reader_new(data, len);", NL, TAB, "r_tag(&r, GREETINGS_", 0
; tag (uppercase)
c_frag_de_4 db "_TAG);", NL, TAB, 0
; r_fields
c_frag_de_5 db NL, NL, TAB, "if (r.error || r.pos != r.size)", NL, TAB, '{', NL, TAB, TAB, "free_", 0
; tag (lowercase)
c_frag_de_6 db "_packet(pk);", NL, TAB, TAB, "return -1;", NL, TAB, '}', NL, TAB, "return 0;", NL, '}', NL, 0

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
    dq 0, c_rw_type_u8, c_rw_type_u16, c_rw_type_u32, c_rw_type_u64
    dq c_rw_type_i8, c_rw_type_i16, c_rw_type_i32, c_rw_type_i64
    dq c_rw_type_f32, c_rw_type_f64, c_rw_type_str, c_rw_type_data

c_frag_w_1 db "w_", 0
; field type
c_frag_w_2 db "(&w, pk->", 0
; field name
c_frag_w_3 db ");", NL, TAB, 0

c_frag_field_free_1 db NL, TAB, "free(pk->", 0
; field name
c_frag_field_free_2 db ");", NL, TAB, "pk->", 0
; field name
c_frag_field_free_3 db " = NULL;", 0

c_frag_r_1 db "r_", 0
; field type
c_frag_r_2 db "(&r, &pk->", 0
; field name
c_frag_r_3 db ");", NL, TAB, 0

section .text

; Принимает:
; RDI - filename | char*    (не портится)
; RSI - DataParser*
; RDX - дескриптор
; Возвращает:
; RAX - код ошибки (0 - success, 1 - failed to open)
write_output_c:
    push r15
    push r14
    push r13
    push r12

    mov r15, rsi    ; DataParser*
    mov r8, rdx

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

    ; ============ fields begin (ser) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .w_fields_done

.w_write_fields_loop:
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
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, c_frag_w_3
    call write_to_file

; .w_next_field:
    inc r9
    cmp r9, r13
    jb .w_write_fields_loop


; ============ fields end ============ 
.w_fields_done:
    mov rsi, c_frag_de_5
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, c_frag_de_6
    call write_to_file

    mov rsi, c_frag_free_1
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, c_frag_free_2
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, c_frag_free_3
    call write_to_file

    ; ============ fields begin (free) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .free_fields_done

.free_write_fields_loop:
    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    cmp r14, 11 ; str, data по type id идут после 10
    jl .free_next_field

    mov rsi, c_frag_field_free_1
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, c_frag_field_free_2
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, c_frag_field_free_3
    call write_to_file

.free_next_field:
    inc r9
    cmp r9, r13
    jb .free_write_fields_loop


; ============ fields end ============ 
.free_fields_done:
    mov rsi, c_frag_free_4
    call write_to_file

    mov rsi, c_frag_de_1
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, c_frag_de_2
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, c_frag_de_3
    call write_to_file

    mov rsi, [r15]
    call write_to_file_upper

    mov rsi, c_frag_de_4
    call write_to_file

    ; ============ fields begin (de) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .r_fields_done

.r_write_fields_loop:
    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    mov rsi, c_frag_r_1
    call write_to_file

    lea rsi, [rel c_rw_type_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

    mov rsi, c_frag_r_2
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, c_frag_r_3
    call write_to_file

; .r_next_field:
    inc r9
    cmp r9, r13
    jb .r_write_fields_loop


; ============ fields end ============ 
.r_fields_done:
    mov rsi, c_frag_de_5
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, c_frag_de_6
    call write_to_file

    xor eax, eax
    pop r12
    pop r13
    pop r14
    pop r15
    ret
section .rodata
h_start db NL, "// H SECTION:", NL, "#pragma once", NL, NL, "#include <stdint.h>", NL, "#include <stddef.h>", NL, NL, "#define ", 0
; tag (upper)
h_frag_models_1 db "_PACKET_TAG ", QUOTE, 0
; tag 
h_frag_models_2 db "Packet", QUOTE, NL, "typedef struct {", NL, TAB, 0
; fields
h_fields_semicolon db ';', NL, TAB, 0
h_frag_models_3 db NL, "} ", 0
; tag
h_frag_models_4 db "Packet;", NL, NL, 0

h_frag_1 db "#ifdef __cplusplus", NL, "extern ", QUOTE, 'C', QUOTE, " {", NL, "#endif", NL, NL, "unsigned char *ser_", 0
; tag (lower)
h_frag_2 db "_packet(const ", 0
; tag
h_frag_3 db "Packet *pk, size_t *out_size);", NL, "void free_", 0
; tag (lower)
h_frag_4 db "_packet(", 0
; tag
h_frag_5 db "Packet *pk);", NL, "int de_", 0
; tag (lower)
h_frag_6 db "_packet(const unsigned char *data, size_t len, ", 0
; tag
h_frag_7 db "Packet *pk);", NL, NL, "#ifdef __cplusplus", NL, '}', NL, "#endif", 0

h_type_u8:    db "uint8_t ", 0
h_type_u16:   db "uint16_t ", 0
h_type_u32:   db "uint32_t ", 0
h_type_u64:   db "uint64_t ", 0
h_type_i8:    db "int8_t ", 0
h_type_i16:   db "int16_t ", 0
h_type_i32:   db "int32_t ", 0
h_type_i64:   db "int64_t ", 0
h_type_f32:   db "float ", 0
h_type_f64:   db "double ", 0
h_type_str:   db "char* ", 0
h_type_data:  db "char* ", 0

h_type_names:
    dq 0, h_type_u8, h_type_u16, h_type_u32, h_type_u64
    dq h_type_i8, h_type_i16, h_type_i32, h_type_i64
    dq h_type_f32, h_type_f64, h_type_str, h_type_data

section .text
; Принимает:
; RDI - filename | char*    (не портится)
; RSI - DataParser*
write_output_h:
    push r15
    push r14
    push r13
    push r12

    mov r15, rsi    ; DataParser*
    mov r8, rdx

    mov rsi, h_start
    call write_to_file

    mov rsi, [r15]
    call write_to_file_upper

    mov rsi, h_frag_models_1
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, h_frag_models_2
    call write_to_file

    ; ============ fields begin (h_models) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .h_fields_done

.h_fields_loop:
    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    lea rsi, [rel h_type_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, h_fields_semicolon
    call write_to_file

; .h_next_field:
    inc r9
    cmp r9, r13
    jb .h_fields_loop


; ============ fields end ============ 
.h_fields_done:
    mov rsi, h_frag_models_3
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, h_frag_models_4
    call write_to_file

    mov rsi, h_frag_1
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, h_frag_2
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, h_frag_3
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, h_frag_4
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, h_frag_5
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, h_frag_6
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, h_frag_7
    call write_to_file
    
    xor eax, eax
    pop r12
    pop r13
    pop r14
    pop r15
    ret

section .data
rs_raw_1 db NL, "// RS (raw) SECTION:", NL, "use std::{ffi::{CStr, c_char, c_int}, ptr};", NL, NL, "#[derive(Default)]", NL, "#[repr(C)]", NL, "pub struct Raw", 0
; tag
rs_raw_2 db "Packet {", NL, 0
; raw fields
rs_raw_3 db "}", NL, NL, "unsafe extern ", QUOTE, 'C', QUOTE, " {", NL, TAB, "pub unsafe fn ser_", 0
; tag (lower)
rs_raw_4 db "_packet(pk: *const Raw", 0
; tag
rs_raw_5 db "Packet, out_size: *mut usize) -> *const u8;", NL, TAB, "pub unsafe fn free_", 0
; tag (lower)
rs_raw_6 db "_packet(pk: *mut Raw", 0
; tag
rs_raw_7 db "Packet);", NL, TAB, "pub unsafe fn de_", 0
; tag (lower)
rs_raw_8 db "_packet(data: *const u8, size: usize, pk: *mut Raw", 0
; tag
rs_raw_9 db "acket) -> c_int;", NL, '}', NL, "// RS SECTION:", NL, 0

rs_raw_field_mod db TAB, "pub ", 0

rs_raw_type_u8:    db ": u8,", NL, 0
rs_raw_type_u16:   db ": u16,", NL, 0
rs_raw_type_u32:   db ": u32,", NL, 0
rs_raw_type_u64:   db ": u64,", NL, 0
rs_raw_type_i8:    db ": i8,", NL, 0
rs_raw_type_i16:   db ": i16,", NL, 0
rs_raw_type_i32:   db ": i32,", NL, 0
rs_raw_type_i64:   db ": i64,", NL, 0
rs_raw_type_f32:   db ": f32,", NL, 0
rs_raw_type_f64:   db ": f64,", NL, 0
rs_raw_type_str:   db ": *const c_char,", NL, 0
rs_raw_type_data:  db ": *const u8,", NL, 0

rs_raw_type_names:
    dq 0, rs_raw_type_u8, rs_raw_type_u16, rs_raw_type_u32, rs_raw_type_u64
    dq rs_raw_type_i8, rs_raw_type_i16, rs_raw_type_i32, rs_raw_type_i64
    dq rs_raw_type_f32, rs_raw_type_f64, rs_raw_type_str, rs_raw_type_data

rs_frag_1 db "#[derive(Debug)]", NL, "pub struct ", 0
; tag
rs_frag_2 db "Packet {", NL, 0
; fields
rs_frag_3 db "}", NL, NL, "impl ", 0
; tag
rs_frag_4 db "Packet {", 0

rs_type_u8:    db ": u8,", NL, 0
rs_type_u16:   db ": u16,", NL, 0
rs_type_u32:   db ": u32,", NL, 0
rs_type_u64:   db ": u64,", NL, 0
rs_type_i8:    db ": i8,", NL, 0
rs_type_i16:   db ": i16,", NL, 0
rs_type_i32:   db ": i32,", NL, 0
rs_type_i64:   db ": i64,", NL, 0
rs_type_f32:   db ": f32,", NL, 0
rs_type_f64:   db ": f64,", NL, 0
rs_type_str:   db ": CString,", NL, 0
rs_type_data:  db ": *const u8,", NL, 0

rs_type_names:
    dq 0, rs_type_u8, rs_type_u16, rs_type_u32, rs_type_u64
    dq rs_type_i8, rs_type_i16, rs_type_i32, rs_type_i64
    dq rs_type_f32, rs_type_f64, rs_type_str, rs_type_data

section .text
; Принимает:
; RDI - filename | char*    (не портится)
; RSI - DataParser*
write_output_rs:
    push r15
    push r14
    push r13
    push r12

    mov r15, rsi    ; DataParser*
    mov r8, rdx

    mov rsi, rs_raw_1
    call write_to_file


    mov rsi, [r15]
    call write_to_file


    mov rsi, rs_raw_2
    call write_to_file

    ; ============ fields begin (rs_raw) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_raw_fields_done

.rs_raw_fields_loop:
    mov rsi, rs_raw_field_mod
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    lea rsi, [rel rs_raw_type_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

; .rs_raw_next_field:
    inc r9
    cmp r9, r13
    jb .rs_raw_fields_loop


; ============ fields end ============ 
.rs_raw_fields_done:
    mov rsi, rs_raw_3
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, rs_raw_4
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_raw_5
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, rs_raw_6
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_raw_7
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, rs_raw_8
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_raw_9
    call write_to_file

    mov rsi, rs_frag_1
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_2
    call write_to_file


    ; ============ fields begin (rs) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_fields_done

.rs_fields_loop:
    mov rsi, rs_raw_field_mod
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    lea rsi, [rel rs_type_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

; .rs_next_field:
    inc r9
    cmp r9, r13
    jb .rs_fields_loop


; ============ fields end ============ 
.rs_fields_done:
    mov rsi, rs_frag_3
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    xor eax, eax
    pop r12
    pop r13
    pop r14
    pop r15
    ret