bits 16
org 0x8000

start:
    cli
    cld
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov si, stage_msg
    call print16
    ; checking cpu compatability
    call check_cpuid
    call check_msr
    call check_pae
    call check_long
    call enable_a20 ;; assuming this works we have not yet tested it
    cli

    lgdt [gdt_descriptor] ; loading descriptor into lgdt register (special purpose register)
    mov eax, cr0
    or eax, 0x01
    mov cr0, eax              ; enable protected mode

    jmp dword 0x08:protected_mode

halt:
    cli
    hlt
    jmp halt


stage_msg db "Stage 2 Running..." , 0

print16:
    .print16_char:
        mov al, [si]
        inc si ; si++
        cmp al, 0
            jz .finish16
        mov ah, 0x0E
        int 0x10
        jmp .print16_char
    .finish16:
        ret

check_cpuid:
    pushfd ; pushes eflags a 32-bit register that contains critical cpu metadata
    pop eax ; removed 4bytes from the top of the stack and store it inside eax (accumulator) 4-byte register
    mov ecx, eax ;; old eflags

    xor eax, 0x200000
    push eax ; pushing modified eflags at 32-bit
    popfd ; loading modified eflags into register
    pushfd
    pop eax ; copying the top 4 bytes of stack into eax
    xor eax, ecx ; xor if 1 means it changed 0 means no changed
    test eax, 0x200000
    jz .no_cpuid ; jump if zero
    push ecx
    popfd
    ret ; return if not

    .no_cpuid:
        jmp halt

check_pae:
    mov eax,1
    cpuid
    test edx, 0x40
    jz no_pae
    ret

    no_pae:
        jmp halt

check_msr:
    mov eax,1
    cpuid
    test edx,0x20
    jz no_msr
    ret

    no_msr:
        jmp halt

check_long:
    mov eax , 0x80000000 ; asks for the highest possible function number supported by the cpuid
    cpuid
    cmp eax,0x80000001 ; check if it has extended cpu id functions no functions == no long_mode

    jb no_long

    mov eax, 0x80000001 ; having ex-cpuid doesn't gurantee you long mode so we check further
    cpuid ; 29th bit will tell u if it support long mode or not
    test edx, 0x20000000

    jz no_long
    ret

    no_long:
        jmp halt

enable_a20:
    in al, 0x92
    or al, 0x02 ; a20 flag enable
    and al, 0xFE ; fast reset enable
    out 0x92, al
    ret

gdt_start:
    gdt_null:
        dq 0x00
    gdt_code32:
        dq 0x00CF9A000000FFFF

    gdt_data32:
        dq 0x00CF92000000FFFF

    gdt_code64:
        dq 0x00AF9A000000FFFF

    gdt_data64:
        dq 0x00CF92000000FFFF
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start



; ------------------

bits 32

align 4096, db 0
pml4:
    times 4096 db 0 ; allocate the memory

align 4096, db 0
pdpt:
    times 4096 db 0

align 4096, db 0
pd:
    times 4096 db 0

protected_mode:
    mov ax, 0x10
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov esp, 0x200000

    ; clear the VGA text buffer so BIOS/boot messages don't pollute the output
    mov edi, 0xB8000
    mov ecx, 80 * 25
    mov ax, 0x0F20 ; space character (0x20) with white-on-black attribute (0x0F)
    rep stosw

    mov esi, pm_msg
    call print32
    ; linking tables

    ; pml4[0] -> pdpt
    mov eax, pdpt
    or eax, 0x03 ; enable read/write permission flags
    mov [pml4], eax

    ; pdpt[0] -> pd
    mov eax, pd
    or eax, 0x03
    mov [pdpt], eax

    ; adding dummy entries to page directory
    mov edi , pd
    mov ecx, 512
    mov eax, 0x83

    .populate_pd:
        mov [edi], eax
        add eax, 0x200000
        add edi, 8
        loop .populate_pd ; dec ecx by 1

    ; enable CR4.pae phyiscal address extension
    mov eax, cr4
    or eax, 0x20
    mov cr4, eax

    ; load cr3 with pml address
    mov eax, pml4
    mov cr3, eax

    ; bye bye 32-bit is dead enter 64-bit long mode enable
    mov ecx, 0xC0000080 ; address of model-specific register IA32_EFER
    rdmsr ; read msr (model speific register) returns data in edx:eax (64-bit split into two 32-bit registers)
    or eax, 0x100 ; flip bit 8 enables
    wrmsr

    ; enable 64-bit paging
    mov eax, cr0
    or eax, 0x80000000 ; enable bit 31
    mov cr0, eax

    ; jumping to long mode
    jmp 0x18:long_mode

pm_msg db "32-Bit Mode Enabled", 0

print32:
    mov edi, 0xB8000 ; vga memory starting
    print32_char:
        lodsb; loads one character from esi into al
        test al,al
        jz .finish32

        mov ah , 0x0F ; color property of the text
        mov [edi], ax
        ; each character occupies two bytes understand one for character and one for color
        add edi, 2 ; jump two bytes
        jmp print32_char

    .finish32:
        ret



bits 64

long_mode:
    ; bootloader has came to 64-bit mode
    mov ax, 0x20

    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov rsp, 0x300000

    lea rsi, [rel lm_msg]
    call print64
    cld
    ; copying kernel into main memory of 64-bit
    mov rsi, 0xC200 ; kernel source address
    mov rdi, 0x400000
    mov ecx, 223 ; kernel_size
    rep movsb

    ;; invoking the kernel

    jmp 0x400000



print64:
    mov rdi, 0xB8000 + 2*80*2 ; two text rows below the 32-bit message
    print64_char:
        lodsb
        test al,al
        jz .finish64

        mov ah, 0x0F
        mov [rdi], ax
        add rdi,2
        jmp print64_char
    .finish64:
        ret

lm_msg db "Enabled 64-Bit Mode", 0

long_halt:
    cli
    hlt
    jmp long_halt
