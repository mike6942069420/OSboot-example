AC          := nasm
SRC_DIR     := src
BUILD_DIR   := build
BIN_NAME    := bootloader
BIN_OUT     := $(BUILD_DIR)/$(BIN_NAME).bin

ASM_MAIN    := $(SRC_DIR)/bootloader.asm

all: $(BIN_OUT)

$(BIN_OUT): $(ASM_MAIN)
	@mkdir -p $(dir $@)
	$(AC) -f bin $< -o $@
	@echo "Binary size: $$(stat -c%s $@) bytes"

disasm: $(BIN_OUT)
	@echo "Disassembling $< ..."
	ndisasm -b 16 -o 0x7C00  $< > $(BUILD_DIR)/$(BIN_NAME).asm
	@echo "Disassembly saved to $(BUILD_DIR)/$(BIN_NAME).asm"

run: clean disasm
	@echo "Running the kernel..."
	qemu-system-x86_64 -drive format=raw,file=$(BIN_OUT) -s -S

clean:
	rm -rf $(BUILD_DIR)
