default rel
global _start

section .text
_start:

exit:
    mov rax, 60
    syscall
