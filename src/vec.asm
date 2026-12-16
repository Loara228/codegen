; struc Vec
;     .ptr    resq 1
;     .len    resd 1
;     .cap    resd 1

; ; Возврвщает:
; ; RAX - vec ptr : uint64
; ; RSI - T_size
; vec_create: