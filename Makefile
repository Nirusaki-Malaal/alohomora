.PHONY: build boot clean

build:
	# Assembling The Bootloader Binaries
	mkdir -p ./build ./images
	nasm -f bin './bootloader/stage1.asm' -o './build/stage1.bin'
	nasm -f bin './bootloader/stage2.asm' -o './build/stage2.bin'

	# Writing a 10MiB Raw Image with Zeroes and nothing else
	dd if=/dev/zero of=./images/alohomora.img bs=1M count=10

	# Writing Stage 1 (Boot Sector into First 512 Bytes)
	dd if=./build/stage1.bin of=./images/alohomora.img conv=notrunc

	# Writing Stage 2 (From Sector 1 onwards) image is ready now to boot
	dd if=./build/stage2.bin of=./images/alohomora.img seek=1 conv=notrunc

boot:
	qemu-system-x86_64 -machine pc -drive file=./images/alohomora.img,format=raw,if=ide -boot c -vga std -display gtk -no-reboot -no-shutdown
clean:
	rm -rf ./build ./images
