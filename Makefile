.DEFAULT_GOAL := all

EFI_CRT := $(shell dpkg -L gnu-efi | awk '/\/crt0-efi-x86_64\.o$$/ {print; exit}')
EFI_LDS := $(shell dpkg -L gnu-efi | awk '/\/elf_x86_64_efi\.lds$$/ {print; exit}')
EFI_LIB_DIR := $(dir $(EFI_CRT))
EFI_APP := EFI/BOOT/BOOTX64.EFI

.PHONY: all check clean

all: $(EFI_APP)

boot.o: boot.cpp
	g++ -std=c++17 -I/usr/include/efi -I/usr/include/efi/x86_64 \
	    -ffreestanding -fpic -fshort-wchar -fno-stack-protector \
	    -fno-exceptions -fno-rtti -mno-red-zone -DEFI_FUNCTION_WRAPPER \
	    -c $< -o $@

boot.so: boot.o $(EFI_CRT) $(EFI_LDS)
	ld -nostdlib -znocombreloc -T "$(EFI_LDS)" \
	    -shared -Bsymbolic "$(EFI_CRT)" $< \
	    -L "$(EFI_LIB_DIR)" -lefi -lgnuefi -o $@

$(EFI_APP): boot.so
	mkdir -p $(@D)
	objcopy -j .text -j .sdata -j .data -j .rodata \
	    -j .dynamic -j .dynsym -j .rel -j .rela \
	    -j '.rel.*' -j '.rela.*' -j .reloc \
	    -O efi-app-x86_64 $< $@

check: $(EFI_APP)
	file "$(EFI_APP)"

clean:
	rm -f boot.o boot.so "$(EFI_APP)"
