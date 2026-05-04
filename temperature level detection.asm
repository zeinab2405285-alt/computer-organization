org 100h            ; .COM program

jmp start

; -----------------------
; DATA
; -----------------------
prompt       db 'Enter temperature (C) (0-255): $'
buffer       db 3,0, 3 dup(0)    ; maxLen=3, actualLen, chars...
msg_invalid  db 13,10,'Invalid input. Only digits allowed.$'
msg_low      db 13,10,'Temperature status: LOW (<20 C).$'
msg_normal   db 13,10,'Temperature status: NORMAL (20-35 C).$'
msg_high     db 13,10,'Temperature status: HIGH (>35 C).$'

; -----------------------
; CODE
; -----------------------
start:
    ; ensure DS points to our segment (safe for .COM in 8086 emulators)
    push cs
    pop ds

    ; print prompt
    mov dx, offset prompt
    mov ah, 09h
    int 21h

    ; buffered input AH=0Ah
    mov dx, offset buffer
    mov ah, 0Ah
    int 21h

    ; SI -> first character
    mov si, offset buffer + 2

    ; load length into DL and zero-extend into DX, then move to DI
    xor dx, dx
    mov dl, [buffer + 1]    ; DL = actual length (0..3)
    cmp dl, 0
    je invalid               ; nothing entered
    mov di, dx               ; DI = length (16-bit counter)

    xor bx, bx               ; BX = accumulator (numeric value)

parse_loop:
    mov al, [si]             ; get next char
    cmp al, '0'
    jb invalid
    cmp al, '9'
    ja invalid

    sub al, '0'              ; AL = digit (0..9)

    ; keep digit in CX safely (zero-extend)
    xor cx, cx
    mov cl, al               ; CX = digit

    ; AX := BX * 10  (compute in AX)
    mov ax, bx
    shl ax, 1
    shl ax, 1
    shl ax, 1
    add ax, bx
    add ax, bx
    ; Now AX = BX * 10

    ; move AX back to BX and add digit from CX
    mov bx, ax
    add bx, cx

    inc si
    dec di
    jnz parse_loop

    ; BX now contains numeric temperature value
    cmp bx, 20
    jb .low
    cmp bx, 35
    jbe .normal
    jmp .high

.low:
    mov dx, offset msg_low
    mov ah, 09h
    int 21h
    jmp .exit

.normal:
    mov dx, offset msg_normal
    mov ah, 09h
    int 21h
    jmp .exit

.high:
    mov dx, offset msg_high
    mov ah, 09h
    int 21h
    jmp .exit

.invalid_msg:
    mov dx, offset msg_invalid
    mov ah, 09h
    int 21h
    jmp .exit

invalid:
    jmp .invalid_msg

.exit:
    ; old-style exit suitable for simple 8086 emulators
    int 20h

end start
