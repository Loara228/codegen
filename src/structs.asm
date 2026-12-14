struc ParseResult
    .langs       resb 1
    .padding     resb 7
    .input_path  resq 1
    .output_path resq 1
endstruc

; ParseResult.langs
FILE_NONE    equ 0
FILE_C       equ 1 << 0
FILE_H       equ 1 << 1
FILE_RS      equ 1 << 2
