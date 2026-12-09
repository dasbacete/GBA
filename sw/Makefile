
# ============================================================
# ARM7TDMI bare-metal software build
#
# Usage:
#   make PROJECT=app1
#   make PROJECT=app1 disassemble
#   make PROJECT=app1 clean
# ============================================================

CROSS_COMPILE ?= arm-none-eabi-
CC      := $(CROSS_COMPILE)gcc
OBJCOPY := $(CROSS_COMPILE)objcopy
OBJDUMP := $(CROSS_COMPILE)objdump
SIZE    := $(CROSS_COMPILE)size

PYTHON ?= python3

# Application
ifndef PROJECT
$(error Please specify PROJECT, e.g. make PROJECT=app1)
endif

# Directories
APP_DIR   := apps/$(PROJECT)
BUILD_DIR := build

# Sources
C_SRC         := $(APP_DIR)/main.c
BOOT_SRC      := firmware/boot.s
LINKER_SCRIPT := firmware/linker/linker.ld

# Outputs
C_OBJ   := $(BUILD_DIR)/main.o
BOOT_OBJ := $(BUILD_DIR)/boot.o

ELF     := $(BUILD_DIR)/main.elf
BIN     := $(BUILD_DIR)/main.bin
HEX     := $(BUILD_DIR)/main.hex
ASM     := $(BUILD_DIR)/main.s
DISASM  := $(BUILD_DIR)/main.disasm

# ARM7TDMI flags
CPU_FLAGS := -mcpu=arm7tdmi -marm

CFLAGS := $(CPU_FLAGS) \
          -O0 -g \
          -ffreestanding \
          -fno-builtin \
          -fno-pic -fno-pie \
          -fno-unwind-tables \
          -fno-asynchronous-unwind-tables \
          -Wall -Wextra

ASFLAGS := $(CPU_FLAGS)

LDFLAGS := $(CPU_FLAGS) \
           -nostdlib -nostartfiles -no-pie \
           -Wl,--build-id=none \
           -T $(LINKER_SCRIPT)

.PHONY: all
all: $(ELF) $(BIN) $(HEX) $(ASM)
	@echo ""
	@echo "Build completed: $(PROJECT)"
	@echo "Output directory: $(BUILD_DIR)"

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(C_OBJ): $(C_SRC) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(BOOT_OBJ): $(BOOT_SRC) | $(BUILD_DIR)
	$(CC) $(ASFLAGS) -c $< -o $@

$(ASM): $(C_SRC) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -S $< -o $@

$(ELF): $(C_OBJ) $(BOOT_OBJ) $(LINKER_SCRIPT)
	$(CC) $(LDFLAGS) $(C_OBJ) $(BOOT_OBJ) -lgcc -o $@

$(BIN): $(ELF)
	$(OBJCOPY) -O binary $< $@

$(HEX): $(BIN)
	$(PYTHON) -c 'from pathlib import Path; import struct; p=Path("$<"); d=p.read_bytes(); d+=b"\0"*((-len(d))%4); w=struct.iter_unpack("<I",d); Path("$@").write_text("".join(f"{x[0]:08x}\n" for x in w))'

.PHONY: disassemble
disassemble: $(ELF)
	$(OBJDUMP) -d -S $(ELF) > $(DISASM)

.PHONY: size
size: $(ELF)
	$(SIZE) $(ELF)

.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)

