ASM      = nasm
LD       = ld
ASMFLAGS = -f elf64 -g -F dwarf -Isrc/
LDFLAGS  =

SRC_DIR   = src
BUILD_DIR = build

ALL_SRCS = $(wildcard $(SRC_DIR)/*.asm)

BIN_NAME = codegen
OBJ_NAME = codegen.o

TARGET_BIN = $(BUILD_DIR)/$(BIN_NAME)
TARGET_OBJ = $(BUILD_DIR)/$(OBJ_NAME)

# Аргументы по умолчанию для запуска
ARGS ?=

.PHONY: all lib run clean

all: $(TARGET_BIN)

# Компиляция и запуск проекта с аргументами
run: $(TARGET_BIN)
	./$(TARGET_BIN) $(ARGS)

$(TARGET_BIN): $(ALL_SRCS) | $(BUILD_DIR)
	$(ASM) $(ASMFLAGS) $(SRC_DIR)/entry.asm -o $(BUILD_DIR)/entry.o
	$(LD) $(LDFLAGS) $(BUILD_DIR)/entry.o -o $@

# Компиляция только codegen.asm в объектный файл для C/C++
lib: $(TARGET_OBJ)

$(TARGET_OBJ): $(ALL_SRCS) | $(BUILD_DIR)
	$(ASM) $(ASMFLAGS) $(SRC_DIR)/codegen.asm -o $@

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

clean:
	rm -rf $(BUILD_DIR)
