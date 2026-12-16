default rel

SYS_READ    equ 0
SYS_WRITE   equ 1
SYS_OPEN    equ 2
SYS_CLOSE   equ 3

SYS_EXIT    equ 60

SYS_BRK     equ 12

O_RDONLY    equ 0
O_WRONLY    equ 0x1
O_RDWR      equ 0x2

STDOUT      equ 0x1
STDERR      equ 0x2

%INCLUDE "structs.asm"
%INCLUDE "io.asm"
%INCLUDE "args.asm"     ; парсинг аргументов
%INCLUDE "str.asm"
%INCLUDE "vec.asm"