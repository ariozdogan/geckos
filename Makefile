# Cross-compiler tools
AS      = i686-elf-as
CXX     = i686-elf-g++
LD      = i686-elf-gcc

# Flags
CXXFLAGS = -ffreestanding -O2 -Wall -Wextra -fno-exceptions -fno-rtti -Iinclude
LDFLAGS  = -T linker.ld -ffreestanding -O2 -nostdlib
LIBS     = -lgcc

# Directories
SRC_DIR   = src
BUILD_DIR = build
ISO_DIR   = isodir

# Files
ASM_SRCS  = $(wildcard $(SRC_DIR)/*.s)
CXX_SRCS  = $(wildcard $(SRC_DIR)/*.cpp)
OBJS      = $(patsubst $(SRC_DIR)/%.s,$(BUILD_DIR)/%.o,$(ASM_SRCS)) \
            $(patsubst $(SRC_DIR)/%.cpp,$(BUILD_DIR)/%.o,$(CXX_SRCS))

KERNEL_BIN = $(BUILD_DIR)/myos.bin
ISO_FILE   = myos.iso

# Default target
all: $(ISO_FILE)

# Create build directory if it doesn't exist
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Assemble .s files
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.s | $(BUILD_DIR)
	$(AS) $< -o $@

# Compile .cpp files
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.cpp | $(BUILD_DIR)
	$(CXX) -c $< -o $@ $(CXXFLAGS)

# Link kernel binary
$(KERNEL_BIN): $(OBJS) linker.ld
	$(LD) $(LDFLAGS) -o $@ $(OBJS) $(LIBS)

# Build bootable ISO
$(ISO_FILE): $(KERNEL_BIN)
	mkdir -p $(ISO_DIR)/boot/grub
	cp $(KERNEL_BIN) $(ISO_DIR)/boot/myos.bin
	printf 'menuentry "geckOS" {\n\tmultiboot /boot/myos.bin\n}\n' > $(ISO_DIR)/boot/grub/grub.cfg
	grub-mkrescue -o $@ $(ISO_DIR)

# Build and run in QEMU
run: $(ISO_FILE)
	qemu-system-i386 -cdrom $(ISO_FILE)

# Clean build artifacts
clean:
	rm -rf $(BUILD_DIR) $(ISO_DIR) $(ISO_FILE)

.PHONY: all run clean