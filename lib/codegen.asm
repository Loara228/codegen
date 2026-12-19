default rel

SYS_READ    equ 0
SYS_WRITE   equ 1
SYS_OPEN    equ 2
SYS_CLOSE   equ 3

SYS_EXIT    equ 60

SYS_BRK     equ 12

; Флаги чтения SYS_READ
O_RDONLY    equ 0
O_WRONLY    equ 0x1
O_RDWR      equ 0x2

; Флаги записи SYS_WRITE
O_WRONLY    equ 1o
O_CREATE    equ 100o
O_TRUNCATE  equ 1000o

STDOUT      equ 0x1
STDERR      equ 0x2

%INCLUDE "io.asm"
%INCLUDE "str.asm"

%INCLUDE "args.asm"     ; парсинг аргументов
%INCLUDE "parser.asm"   ; парсер входного файла
%INCLUDE "writer.asm"   ; выходные файлы