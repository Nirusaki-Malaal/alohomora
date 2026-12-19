from math import ceil
import os
import re

size = os.path.getsize("../build/stage2.bin")
print(f"There Size of Stage 2 is {size}")
sectors = ceil(size / 512)
print(f"There are {sectors}")

with open("../bootloader/stage1.asm", "r") as file:
    content = file.read()
    content = re.sub(
    r"dw\s+\d+\s*; Read \d+ sectors",
    f"dw {sectors} ; Read {sectors} sectors",
    content)

with open("../bootloader/stage1.asm", "w") as file:
    file.write(content)
print("Sectors Placed Succesfully in Stage 1")
