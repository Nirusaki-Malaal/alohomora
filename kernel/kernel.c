void kernel_main(void);

unsigned char clr_vga(volatile unsigned short* vga) {
    for(unsigned short i = 0 ; i < 80 * 25; i++) {
        vga[i] = 0x0F00; // 0x0F means white on black 0x00 1st byte means empty character
    }
    return 0;
}


void kernel_main(void) {
    volatile unsigned short* vga = (unsigned short*) 0xB8000; // vga memory starts here , volatile prevents the compiler from optimizing the variable
    char *message = "We Have Sucessfully Invoked The Kernel";
    clr_vga(vga); // clearing buffer from the bootloader
    for(unsigned short i = 0 ; message[i] != '\0'; i++) { // printing my little string
        vga[i] = (0x0F << 8) | message[i];
    }
    while(1) {
        __asm__ volatile ("hlt");
    }
}
