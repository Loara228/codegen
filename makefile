ASM      = nasm
ASMFLAGS = -f elf64 -g -F dwarf -Ilib/

SRC_DIR   = lib
BUILD_DIR = build
CLI_DIR   = cli

ALL_SRCS = $(wildcard $(SRC_DIR)/*.asm)
TARGET_OBJ = $(BUILD_DIR)/codegen.o

.PHONY: all lib cli clean

all: lib cli
lib: $(TARGET_OBJ)

$(TARGET_OBJ): $(ALL_SRCS) | $(BUILD_DIR)
	$(ASM) $(ASMFLAGS) $(SRC_DIR)/codegen.asm -o $@

cli: lib
	cd $(CLI_DIR) && cargo build

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

clean:
	rm -rf $(BUILD_DIR)
	cd $(CLI_DIR) && cargo clean
