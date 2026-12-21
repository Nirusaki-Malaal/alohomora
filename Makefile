.PHONY: build_kernel build_image boot clean

build_uefi:
	gcc -c "./bootloader/uefi/bootloader.c" -o "./build/bootloader.o" # gives u an unlinked object

build_kernel:
	gcc -c ./kernel/kernel.c -o ./build/kernel.o -ffreestanding -m64 -mno-red-zone -fno-stack-protector -fno-pic -fno-pie -ffunction-sections
	ld -m elf_x86_64 --oformat binary -T ./kernel/linker.ld -o ./build/kernel.bin ./build/kernel.o
build_image:
	# Assembling The Bootloader Binaries
	mkdir -p ./build ./images

	gcc -c ./kernel/kernel.c -o ./build/kernel.o -ffreestanding -m64 -mno-red-zone -fno-stack-protector -fno-pic -fno-pie -ffunction-sections
	ld -m elf_x86_64 --oformat binary -T ./kernel/linker.ld -o ./build/kernel.bin ./build/kernel.o

	nasm -f bin './bootloader/mbr/stage2.asm' -o './build/stage2.bin'
	python3 ./scripts/place_sectors.py
	nasm -f bin './bootloader/mbr/stage2.asm' -o './build/stage2.bin'
	nasm -f bin './bootloader/mbr/stage1.asm' -o './build/stage1.bin'



	# Writing a 10MiB Raw Image with Zeroes and nothing else
	dd if=/dev/zero of=./images/alohomora.img bs=1M count=10

	# Writing Stage 1 (Boot Sector into First 512 Bytes)
	dd if=./build/stage1.bin of=./images/alohomora.img conv=notrunc

	# Writing Stage 2 (From Sector 1 onwards) image is ready now to boot
	dd if=./build/stage2.bin of=./images/alohomora.img seek=1 conv=notrunc

	# Writing The Kernel Into the Image
	size=$$(stat -c %s ./build/stage2.bin); \
	sectors=$$(( (size + 511) / 512 )); \
	seek_kernel=$$((sectors + 1)); \
	dd if=./build/kernel.bin of=./images/alohomora.img seek=$$seek_kernel conv=notrunc


boot:
	qemu-system-x86_64 -machine pc -drive file=./images/alohomora.img,format=raw,if=ide -boot c -vga std -display gtk -no-reboot -no-shutdown
clean:
	rm -rf ./build ./images
