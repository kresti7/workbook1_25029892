CC        = gcc
NASM      = nasm
CFLAGS    = -m32
NASMFLAGS = -f elf -I src/

PROGS = task1 task1_2 task2a task2b task2c
OBJS  = src/driver.o src/asm_io.o

all: $(PROGS)

task1: src/task1.o $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@

task1_2: src/task1_2.o $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@

task2a: src/task2a.o $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@

task2b: src/task2b.o $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@

task2c: src/task2c.o $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@

src/%.o: src/%.asm src/asm_io.inc
	$(NASM) $(NASMFLAGS) $< -o $@

src/driver.o: src/driver.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f src/*.o $(PROGS)

.PHONY: all clean
