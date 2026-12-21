import os
import re

SECTOR_SIZE = 512

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUILD = os.path.join(ROOT, "build")
MBR = os.path.join(ROOT, "bootloader", "mbr")
STAGE1 = os.path.join(MBR, "stage1.asm")
STAGE2 = os.path.join(MBR, "stage2.asm")

stage2_size = os.path.getsize(os.path.join(BUILD, "stage2.bin"))
kernel_size = os.path.getsize(os.path.join(BUILD, "kernel.bin"))
stage2_sectors = (stage2_size + SECTOR_SIZE - 1) // SECTOR_SIZE
sector_count = stage2_sectors + (kernel_size + SECTOR_SIZE - 1) // SECTOR_SIZE
kernel_source = 0x8000 + stage2_sectors * SECTOR_SIZE

stage1 = open(STAGE1).read()
stage1, count = re.subn(
    r"dw\s+\d+\s*;\s*Read\s+\d+\s+sectors",
    f"dw {sector_count} ; Read {sector_count} sectors",
    stage1,
)
assert count == 1, "Could not find stage 1 sector count"
open(STAGE1, "w").write(stage1)

stage2 = open(STAGE2).read()
stage2, count = re.subn(
    r"mov\s+rsi,\s*0x[0-9A-Fa-f]+\s*;.*kernel.*",
    f"mov rsi, 0x{kernel_source:X} ; kernel source address",
    stage2,
)
assert count == 1, "Could not find kernel source address"
stage2, count = re.subn(
    r"mov\s+ecx,\s*\d+\s*;\s*kernel_size",
    f"mov ecx, {kernel_size} ; kernel_size",
    stage2,
)
assert count == 1, "Could not find kernel size"
open(STAGE2, "w").write(stage2)

print(f"Placed {sector_count} sectors; kernel at 0x{kernel_source:X}, size {kernel_size}")
