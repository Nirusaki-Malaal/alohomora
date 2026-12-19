ENTRY(kernel_main)

SECTIONS
{
    . = 0x400000;
    kernel_start = .;

    .text :
    {
        *(.text.kernel_main)
        *(.text*)
    }

    .rodata :
    {
        *(.rodata*)
    }

    .data :
    {
        *(.data*)
    }

    .bss :
    {
        *(.bss*)
        *(COMMON)
    }
    /DISCARD/ :
    {
        *(.note*)
        *(.eh_frame*)
        *(.comment*)
    }

    kernel_end = .;

}
