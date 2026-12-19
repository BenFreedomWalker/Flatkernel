; Flatkernel DOS kernel core
; 16-bit real mode. Loaded at physical 10000h (segment 1000h, offset 0).
; This file contains kernel services only; the command interpreter and
; utilities belong in Flatcore.

format binary
use16
org 0

start:
    cli
    mov ax, cs
    mov ds, ax
    mov ss, ax
    mov sp, 0FFFEh
    cld

    ; Install the DOS API entry point at interrupt vector 21h.
    xor ax, ax
    mov es, ax
    mov word [es:21h*4], int21_handler
    mov ax, cs
    mov word [es:21h*4+2], ax

    sti

.kernel_idle:
    hlt
    jmp .kernel_idle

; ---------------------------------------------------------------------------
; INT 21h - initial DOS character services
;
; AH=02h  Write character in DL. Returns character in AL.
; AH=09h  Write DS:DX string terminated by '$'. Returns AL='$'.
; Other functions return AX=0001h and CF=1 (invalid function).
;
; The interrupt frame is left intact for IRET. All general registers except
; AX are preserved; AX and CF carry the function result.
; ---------------------------------------------------------------------------

int21_handler:
    push bx
    push cx
    push dx
    push si
    push di
    push bp
    push ds
    push es

    cmp ah, 02h
    je .write_char
    cmp ah, 09h
    je .write_string

    mov ax, 0001h
    stc
    jmp .return

.write_char:
    mov al, dl
    mov ah, 0Eh
    xor bh, bh
    int 10h
    mov al, dl
    clc
    jmp .return

.write_string:
    mov si, dx
.next_char:
    lodsb
    cmp al, '$'
    je .string_done
    push ds
    push si
    mov ah, 0Eh
    xor bh, bh
    int 10h
    pop si
    pop ds
    jmp .next_char
.string_done:
    mov al, '$'
    clc

.return:
    pop es
    pop ds
    pop bp
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    iret
