CC = gcc
CFLAGS = -Wall -Wextra -O2
NASM = nasm
NASMFLAGS = -f elf64

# Binary names
COMPILER = bc
OBJ_DIR = obj
LIB_OBJ = $(OBJ_DIR)/libb.o

# Paths
SRC_DIR = src
EXAMPLES_DIR = examples

all: $(COMPILER) $(LIB_OBJ)

$(OBJ_DIR):
	mkdir -p $(OBJ_DIR)

$(COMPILER): $(SRC_DIR)/compiler.c
	$(CC) $(CFLAGS) $< -o $@

$(LIB_OBJ): $(SRC_DIR)/libb.c | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Rule to compile a B file to an executable
# Usage: make examples/hello
%: %.b $(COMPILER) $(LIB_OBJ) | $(OBJ_DIR)
	./$(COMPILER) $< > $(OBJ_DIR)/$(notdir $*).asm
	$(NASM) $(NASMFLAGS) $(OBJ_DIR)/$(notdir $*).asm -o $(OBJ_DIR)/$(notdir $*).o
	$(CC) -no-pie -nostartfiles $(OBJ_DIR)/$(notdir $*).o $(LIB_OBJ) -o $*

clean:
	rm -f $(COMPILER)
	rm -rf $(OBJ_DIR)
	find $(EXAMPLES_DIR) -type f -executable -delete

.PHONY: all clean
