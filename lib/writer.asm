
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

section .text

; Принимает:
; RDI - filename | char*
; RSI - DataParser*
; Возвращает:
; RAX - код ошибки (0 - success, 1 - failed to open)
write_output_c:
    push r15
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

    mov rax, SYS_CLOSE
    mov rdi, r8
    syscall

    xor eax, eax
    pop r15
    ret
.err_open:
    mov eax, 1
    pop r15
    ret

.write_w_field_c:


write_output_h:
write_output_rs:
