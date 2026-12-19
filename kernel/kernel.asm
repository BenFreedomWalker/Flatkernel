; Flatkernel real-mode kernel
; Loaded at physical address 0x10000, with CS=DS=0x1000.

format binary
use16
org 0

start:
    cli
    mov ax, cs
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0xFFFE
    sti
    cld

    mov si, banner
    call puts
    mov si, help_hint
    call puts

.command_loop:
    mov si, prompt
    call puts
    mov di, input_buffer
    xor cx, cx

.read_key:
    xor ah, ah
    int 0x16
    cmp al, 13
    je .line_done
    cmp al, 8
    je .backspace
    cmp al, 32
    jb .read_key
    cmp cx, 63
    jae .read_key
    stosb
    inc cx
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    jmp .read_key

.backspace:
    test cx, cx
    jz .read_key
    dec di
    dec cx
    mov ah, 0x0E
    mov al, 8
    int 0x10
    mov al, ' '
    int 0x10
    mov al, 8
    int 0x10
    jmp .read_key

.line_done:
    mov al, 0
    stosb
    call newline
    mov si, input_buffer
    call uppercase

    mov si, input_buffer
    mov di, cmd_help
    call strcmp
    jc .do_help

    mov si, input_buffer
    mov di, cmd_ver
    call strcmp
    jc .do_ver

    mov si, input_buffer
    mov di, cmd_cls
    call strcmp
    jc .do_cls

    mov si, input_buffer
    mov di, cmd_reboot
    call strcmp
    jc .do_reboot

    cmp byte [input_buffer], 0
    je .command_loop
    mov si, unknown_msg
    call puts
    jmp .command_loop

.do_help:
    mov si, help_text
    call puts
    jmp .command_loop

.do_ver:
    mov si, version_text
    call puts
    jmp .command_loop

.do_cls:
    mov ax, 0x0003
    int 0x10
    jmp .command_loop

.do_reboot:
    int 0x19
    jmp .command_loop

puts:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    jmp puts
.done:
    ret

newline:
    mov si, crlf
    jmp puts

uppercase:
    lodsb
    test al, al
    jz .upper_done
    cmp al, 'a'
    jb uppercase
    cmp al, 'z'
    ja uppercase
    sub byte [si-1], 32
    jmp uppercase
.upper_done:
    ret

; Carry set when the zero-terminated strings at DS:SI and DS:DI match.
strcmp:
    push ax
.next:
    lodsb
    cmp al, [di]
    jne .no
    inc di
    test al, al
    jnz .next
    stc
    pop ax
    ret
.no:
    clc
    pop ax
    ret

banner db 'Flatkernel DOS-compatible x86 system', 13, 10, 0
help_hint db 'Type HELP for commands.', 13, 10, 0
prompt db 'A:\>', 0
crlf db 13, 10, 0
cmd_help db 'HELP', 0
cmd_ver db 'VER', 0
cmd_cls db 'CLS', 0
cmd_reboot db 'REBOOT', 0
help_text db 'HELP  show commands', 13, 10
          db 'VER   show version', 13, 10
          db 'CLS   clear screen', 13, 10
          db 'REBOOT restart machine', 13, 10, 0
version_text db 'Flatkernel 0.1.0 (16-bit real mode)', 13, 10, 0
unknown_msg db 'Bad command or file name.', 13, 10, 0
input_buffer rb 64
