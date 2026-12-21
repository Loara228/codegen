
global write_output_c
global write_output_h
global write_output_rs

NL equ 0xA
TAB equ 0x9
QUOTE equ 0x22

section .rodata
c_start db NL, "// C SECTION:", NL, "#include ", QUOTE, "binary_formatter.h", QUOTE, NL, NL, 0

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
c_frag_de_3 db "Packet *pk)", NL, '{', NL, TAB, "if (pk == NULL)", NL, TAB, TAB, "return -1;", NL, TAB, "memset(pk, 0, sizeof *pk);", NL, TAB, "if (data == NULL)", NL, TAB, TAB, "return -1;", NL, NL, TAB, "Reader r = reader_new(data, len);", NL, TAB, "r_tag(&r, ", 0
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

write_output_c:
    push r15
    push r14
    push r13
    push r12

    mov r15, rdi    ; DataParser*
    mov r8, rsi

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
write_output_h:
    push r15
    push r14
    push r13
    push r12

    mov r15, rdi    ; DataParser*
    mov r8, rsi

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
rs_raw_9 db "Packet) -> c_int;", NL, '}', NL, "// RS SECTION:", NL, 0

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
rs_type_data:  db ": Vec<u8>,", NL, 0

rs_type_names:
    dq 0, rs_type_u8, rs_type_u16, rs_type_u32, rs_type_u64
    dq rs_type_i8, rs_type_i16, rs_type_i32, rs_type_i64
    dq rs_type_f32, rs_type_f64, rs_type_str, rs_type_data

rs_frag_5 db NL, TAB, "pub fn new(", 0
; fields (name: type, через ", ")
rs_frag_6 db ") -> Self {", NL, TAB, TAB, "Self {", NL, 0
; init fields
rs_frag_7 db TAB, TAB, "}", NL, TAB, "}", NL, "}", NL, NL, "#[cfg(feature = ", QUOTE, "binary-formatter", QUOTE, ")]", NL, "impl From<&", 0
; tag
rs_frag_8 db "Packet> for Raw", 0
; tag
rs_frag_9 db "Packet {", NL, TAB, "fn from(value: &", 0
; tag
rs_frag_10 db "Packet) -> Self {", NL, TAB, TAB, "Raw", 0
; tag
rs_frag_11 db "Packet {", NL, 0
; from fields
rs_frag_12 db TAB, TAB, "}", NL, TAB, "}", NL, "}", NL, NL, "#[cfg(feature = ", QUOTE, "binary-formatter", QUOTE, ")]", NL, "impl Packet for ", 0
; tag
rs_frag_13 db "Packet {", NL, TAB, "type Raw = Raw", 0
; tag
rs_frag_14 db "Packet;", NL, NL, TAB, "const TAG: &str = ", QUOTE, 0
; tag
rs_frag_15 db "Packet", QUOTE, ";", NL, NL, TAB, "const SER_FUNC: unsafe extern ", QUOTE, 'C', QUOTE, " fn(*const Raw", 0
; tag
rs_frag_16 db "Packet, *mut usize) -> *const u8 =", NL, TAB, TAB, "ser_", 0
; tag (lower)
rs_frag_17 db "_packet;", NL, TAB, "const DE_FUNC: unsafe extern ", QUOTE, 'C', QUOTE, " fn(*const u8, usize, *mut Raw", 0
; tag
rs_frag_18 db "Packet) -> c_int =", NL, TAB, TAB, "de_", 0
; tag (lower)
rs_frag_19 db "_packet;", NL, TAB, "const FREE_FUNC: unsafe extern ", QUOTE, 'C', QUOTE, " fn(*mut Raw", 0
; tag
rs_frag_20 db "Packet) = free_", 0
; tag (lower)
rs_frag_21 db "_packet;", NL, NL, TAB, "unsafe fn from_raw(raw: &Self::Raw) -> Option<Self> {", NL, 0
; null checks
; lets
rs_frag_22 db TAB, TAB, "Some(Self {", NL, 0
; field names
rs_frag_23 db TAB, TAB, "})", NL, TAB, "}", NL, "}", NL, 0

rs_args_sep db ", ", 0
rs_init_field_mod db TAB, TAB, TAB, 0
rs_field_end db ",", NL, 0

rs_arg_type_u8:    db ": u8", 0
rs_arg_type_u16:   db ": u16", 0
rs_arg_type_u32:   db ": u32", 0
rs_arg_type_u64:   db ": u64", 0
rs_arg_type_i8:    db ": i8", 0
rs_arg_type_i16:   db ": i16", 0
rs_arg_type_i32:   db ": i32", 0
rs_arg_type_i64:   db ": i64", 0
rs_arg_type_f32:   db ": f32", 0
rs_arg_type_f64:   db ": f64", 0
rs_arg_type_str:   db ": &str", 0
rs_arg_type_data:  db ": *const u8", 0

rs_arg_type_names:
    dq 0, rs_arg_type_u8, rs_arg_type_u16, rs_arg_type_u32, rs_arg_type_u64
    dq rs_arg_type_i8, rs_arg_type_i16, rs_arg_type_i32, rs_arg_type_i64
    dq rs_arg_type_f32, rs_arg_type_f64, rs_arg_type_str, rs_arg_type_data

rs_new_pre_plain db ": ", 0
rs_new_pre_str   db ": to_cstring(", 0
rs_new_pre_data  db ": copy_c_buffer_unchecked(", 0

rs_new_pre_names:
    dq 0
    times 10 dq rs_new_pre_plain
    dq rs_new_pre_str, rs_new_pre_data

rs_new_post_ptr db "),", NL, 0

rs_new_post_names:
    dq 0
    times 10 dq rs_field_end
    dq rs_new_post_ptr, rs_new_post_ptr

rs_from_value db ": value.", 0
rs_from_post_ptr db ".as_ptr(),", NL, 0

rs_from_post_names:
    dq 0
    times 10 dq rs_field_end
    dq rs_from_post_ptr, rs_from_post_ptr

rs_null_1 db TAB, TAB, "if raw.", 0
; field name
rs_null_2 db ".is_null() {", NL, TAB, TAB, TAB, "return None;", NL, TAB, TAB, "}", NL, 0

rs_let_1 db TAB, TAB, "let ", 0
; field name
rs_let_2 db " = ", 0

rs_let_pre_plain db "raw.", 0
rs_let_pre_str   db "unsafe { CStr::from_ptr(raw.", 0
rs_let_pre_data  db "to_rust_buff_todo(raw.", 0

rs_let_pre_names:
    dq 0
    times 10 dq rs_let_pre_plain
    dq rs_let_pre_str, rs_let_pre_data

rs_let_post_plain db ";", NL, 0
rs_let_post_str   db ") }.to_owned();", NL, 0
rs_let_post_data  db ");", NL, 0

rs_let_post_names:
    dq 0
    times 10 dq rs_let_post_plain
    dq rs_let_post_str, rs_let_post_data

section .text
write_output_rs:
    push r15
    push r14
    push r13
    push r12

    mov r15, rdi    ; DataParser*
    mov r8, rsi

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

    mov rsi, rs_frag_4
    call write_to_file

    mov rsi, rs_frag_5
    call write_to_file

    ; ============ fields begin (rs_new args) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_new_args_done

.rs_new_args_loop:
    test r9, r9
    jz .rs_new_args_no_sep

    mov rsi, rs_args_sep
    call write_to_file

.rs_new_args_no_sep:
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

    lea rsi, [rel rs_arg_type_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

; .rs_new_args_next_field:
    inc r9
    cmp r9, r13
    jb .rs_new_args_loop


; ============ fields end ============ 
.rs_new_args_done:
    mov rsi, rs_frag_6
    call write_to_file

    ; ============ fields begin (rs_new init) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_new_init_done

.rs_new_init_loop:
    mov rsi, rs_init_field_mod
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

    lea rsi, [rel rs_new_pre_names]
    mov rsi, [rsi + r14 * 8]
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

    lea rsi, [rel rs_new_post_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

; .rs_new_init_next_field:
    inc r9
    cmp r9, r13
    jb .rs_new_init_loop


; ============ fields end ============ 
.rs_new_init_done:
    mov rsi, rs_frag_7
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_8
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_9
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_10
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_11
    call write_to_file

    ; ============ fields begin (rs_from) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_from_done

.rs_from_loop:
    mov rsi, rs_init_field_mod
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, rs_from_value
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

    lea rsi, [rel rs_from_post_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

; .rs_from_next_field:
    inc r9
    cmp r9, r13
    jb .rs_from_loop


; ============ fields end ============ 
.rs_from_done:
    mov rsi, rs_frag_12
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_13
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_14
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_15
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_16
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, rs_frag_17
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_18
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, rs_frag_19
    call write_to_file

    mov rsi, [r15]
    call write_to_file

    mov rsi, rs_frag_20
    call write_to_file

    mov rsi, [r15]
    call write_to_file_lower

    mov rsi, rs_frag_21
    call write_to_file

    ; ============ fields begin (rs_null) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_null_done

.rs_null_loop:
    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    cmp r14, 11 ; str, data по type id идут после 10
    jl .rs_null_next_field

    mov rsi, rs_null_1
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, rs_null_2
    call write_to_file

.rs_null_next_field:
    inc r9
    cmp r9, r13
    jb .rs_null_loop


; ============ fields end ============ 
.rs_null_done:
    ; ============ fields begin (rs_let) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_let_done

.rs_let_loop:
    mov rsi, rs_let_1
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, rs_let_2
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    movzx r14, byte [rax + r14 + 16]    ; код типа (1..TYPE_COUNT)

    lea rsi, [rel rs_let_pre_names]
    mov rsi, [rsi + r14 * 8]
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

    lea rsi, [rel rs_let_post_names]
    mov rsi, [rsi + r14 * 8]
    call write_to_file

; .rs_let_next_field:
    inc r9
    cmp r9, r13
    jb .rs_let_loop


; ============ fields end ============ 
.rs_let_done:
    mov rsi, rs_frag_22
    call write_to_file

    ; ============ fields begin (rs_some) ============ 
    xor r9, r9   ; counter
    mov r13, [r15 + DataParser.fields + FieldsBuf.len]
    test r13, r13
    jz .rs_some_done

.rs_some_loop:
    mov rsi, rs_init_field_mod
    call write_to_file

    mov rax, [r15 + DataParser.fields + FieldsBuf.ptr]
    mov r14, r9
    imul r14, 17                        ; r14 = counter * 17
    mov rsi, [rax + r14]
    mov rdx, [rax + r14 + 8]            ; field.len
    call write_to_file_n

    mov rsi, rs_field_end
    call write_to_file

; .rs_some_next_field:
    inc r9
    cmp r9, r13
    jb .rs_some_loop


; ============ fields end ============ 
.rs_some_done:
    mov rsi, rs_frag_23
    call write_to_file

    xor eax, eax
    pop r12
    pop r13
    pop r14
    pop r15
    ret