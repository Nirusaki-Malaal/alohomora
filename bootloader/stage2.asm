bits 16
org 0x8000

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov si, stage_msg
    call print
    call check_cpuid


halt:
    cli
    hlt
    jmp halt


stage_msg db "Stage 2 Running..." , 0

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

check_cpuid:
    pushfd ; pushes eflags a 32-bit register that contains critical cpu metadata
    pop eax ; removed 4bytes from the top of the stack and store it inside eax (accumulator) 4-byte register
    mov ecx, eax ;; old eflags

    xor eax, 0x200000
    push eax ; pushing modified eflags at 32-bit
    popfd ; loading modified eflags into register
    pushfd
    pop eax ; copying the first 4 bytes of stack into ram
    xor eax, ecx ; xor if 1 means it changed 0 means no changed
    test eax, 0x200000
    jz .no_cpuid ; jump if zero
    push ecx
    popfd
    ret ; return if not

    .no_cpuid:
        jmp halt

check_mae_psr:
    mov eax,1
