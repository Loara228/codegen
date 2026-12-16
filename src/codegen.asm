default rel

SYS_READ    equ 0
SYS_WRITE   equ 1
SYS_OPEN    equ 2
SYS_CLOSE   equ 3

SYS_EXIT    equ 60

SYS_MMAP    equ 9
SYS_MUNMAP  equ 11
SYS_BRK     equ 12

PROT_RW     equ 3           ; PROT_READ | PROT_WRITE
MAP_ANON    equ 0x22        ; MAP_PRIVATE | MAP_ANONYMOUS

O_RDONLY    equ 0
O_WRONLY    equ 0x1
O_RDWR      equ 0x2

STDOUT      equ 0x1
STDERR      equ 0x2

%INCLUDE "structs.asm"
%INCLUDE "io.asm"
%INCLUDE "args.asm"     ; парсинг аргументов
%INCLUDE "str.asm"