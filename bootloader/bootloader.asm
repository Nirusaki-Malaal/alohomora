; stage 1 bootloader
BITS 16
org 0x7C00


start:
    cli
    xor ax, ax ; storing 0 faster than moving
    mov ds, ax ; resetting them to zero as they are used by bios invoking the bootloader
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00 ; stacks start here
    mov [boot_drive], dl ;
    sti
    mov si , msg
    call print

.stage_two:
    ; strap the stage 2 here
    mov si, dap
    mov dl, [boot_drive]
    mov ah, 0x42
    INT 0x13

    jc disk_error
    jmp 0x0000:0x8000



halt:
    cli
    hlt
    jmp halt

disk_error:
    mov si , demsg
    call print
    jmp halt

; no execution or data zone
boot_drive: db 0 ; holds address where boot_drive number is stored
msg db "Loading Stage 1...", 0
demsg db "A Disk Error Occured", 0


print:
    .print_char:
        mov al, [si]
        inc si ; si++
        cmp al, 0
            jz .finish
        mov ah, 0x0E
        int 0x10
        jmp .print_char
    .finish:
        ret

align 4
dap:
    db 0x10       ; Packet size: 16 bytes
    db 0          ; Reserved
    dw 33          ; Read 33 sectors now
    dw 0x8000     ; Destination offset
    dw 0x0000     ; Destination segment
    dq 1          ; Starting LBA



times 510-($-$$) db 0
; defines a byte fills it with 0
; $ means where the assembly code ends ex 0x7C03
; $$ where the assembly section starts 0x7C00

dw 0xAA55 ; double word 2-bytes boot signature

; disk address packet
