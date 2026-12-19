FASM ?= fasm
QEMU ?= qemu-system-i386
BUILD := build

.PHONY: all clean run check

all: $(BUILD)/flatkernel.img

$(BUILD):
	mkdir -p $@

$(BUILD)/boot.bin: boot/boot.asm | $(BUILD)
	$(FASM) $< $@

$(BUILD)/kernel.bin: kernel/kernel.asm | $(BUILD)
	$(FASM) $< $@
	test "$$(wc -c < $@)" -le 4096

$(BUILD)/flatkernel.img: $(BUILD)/boot.bin $(BUILD)/kernel.bin
	dd if=/dev/zero of=$@ bs=512 count=2880 status=none
	dd if=$(BUILD)/boot.bin of=$@ conv=notrunc status=none
	dd if=$(BUILD)/kernel.bin of=$@ bs=512 seek=1 conv=notrunc status=none

check: $(BUILD)/boot.bin $(BUILD)/kernel.bin
	test "$$(wc -c < $(BUILD)/boot.bin)" -eq 512
	test "$$(od -An -tx1 -j510 -N2 $(BUILD)/boot.bin | tr -d ' \n')" = 55aa
	test "$$(wc -c < $(BUILD)/kernel.bin)" -le 4096

run: $(BUILD)/flatkernel.img
	$(QEMU) -drive file=$<,format=raw,if=floppy

clean:
	rm -rf $(BUILD)
