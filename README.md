# UFCFWK-15-2 Worksheet 1: An echo of Assembler

All the programs here are 32-bit NASM, linked with a tiny C driver (`src/driver.c`) whose only job is to call `asm_main`. Input and output go through the `asm_io` files from Blackboard.

```
README.md
Makefile
src/
  asm_io.inc, asm_io.asm
  driver.c
  task1.asm, task1_2.asm
  task2a.asm, task2b.asm, task2c.asm
```

To build everything run `make`. `make clean` deletes the object files and executables.

## Task 1

### task1.asm

Adds two integers and prints the answer. The two numbers (15 and 6) are in `.data` and the result has a spot in `.bss`.

```nasm
mov  eax, [integer1]    ; eax = int1
add  eax, [integer2]    ; eax = int1 + int2
mov  [result], eax
call print_int
```

The square brackets are important. `mov eax, [integer1]` loads the number stored there, while `mov eax, integer1` would load the address of the variable instead. `print_int` prints whatever is in `eax`.

`enter 0,0` and `leave` build and tear down the stack frame, and `pusha`/`popa` save and restore all the registers so the C code that called `asm_main` doesn't get anything messed up. `mov eax, 0` right before `leave` is the return value that `main` passes back.

<img width="1096" height="404" alt="task1" src="https://github.com/user-attachments/assets/9523e524-f427-44cf-86a6-7cb63e8b84e9" />


### task1_2.asm

Same idea, but it asks for the two numbers and prints a sentence. The main thing to keep straight is address vs value:

```nasm
mov  eax, msg2          ; address, for print_string
call print_string
mov  eax, [integer1]    ; value, for print_int
call print_int
```

`read_int` puts the number it reads into `eax`, so I copy it into memory straight away. Strings are defined with `db` and end in `, 0` because `print_string` keeps printing until it hits a zero byte.

<img width="751" height="146" alt="task1_2" src="https://github.com/user-attachments/assets/4f4446c2-cdf1-49b8-8ac0-fc1c841b95f0" />


## Task 2

### task2a.asm (name and welcome messages)

It asks for a name, then a number, and the number has to be bigger than 50 and smaller than 100 (so 51 to 99). If it is, the welcome message is printed that many times, otherwise an error is shown.

For the name I read one character at a time with `read_char` (it comes back in `al`) until I get a newline (10), storing each one in a 64 byte buffer in `.bss`. I stop storing at 63 characters so a long name can't run off the end of the buffer, and then put a 0 on the end so `print_string` works on it.

I read the name before the number on purpose. `read_int` doesn't use up the newline after the number, so if the name came second `read_char` would get that leftover newline and give an empty name.

The range check is two compares and jumps:

```nasm
cmp  eax, MIN
jle  too_small          ; n <= 50
cmp  eax, MAX
jge  too_big            ; n >= 100
```

The loop counts down in `esi` with `dec esi` / `jnz greet_loop`. I used `esi` instead of `ecx` because the I/O routines call into C and C is allowed to overwrite `ecx` and `edx`, but not `ebx`, `esi` or `edi`.

[valid run] <img width="649" height="832" alt="task2a" src="https://github.com/user-attachments/assets/5189261d-f693-46a0-ad6c-126e8afc41c3" />

[number too small] <img width="649" height="62" alt="task2a_numbertoosmall" src="https://github.com/user-attachments/assets/ad8bee9d-d1bd-454f-b368-c4f22738ad3c" />


[number too big] <img width="679" height="74" alt="task2a_numbertoobig" src="https://github.com/user-attachments/assets/f57db7ae-0b6b-47e1-b151-22d3d3f0899c" />


### task2b.asm (array and sum)

An array of 100 dwords is reserved with `resd SIZE` (`SIZE` is a `%define` so the 100 only appears once). The first loop fills it so element `i` holds `i + 1`, and the second loop adds everything up in `edx`.

```nasm
fill_loop:
    lea  eax, [ebx + 1]
    mov  [array + ebx*4], eax
    inc  ebx
    cmp  ebx, SIZE
    jl   fill_loop
```

Each element is 4 bytes, which is why the index is multiplied by 4. The total should be 5050.

[task2b output] <img width="653" height="70" alt="task2b" src="https://github.com/user-attachments/assets/ef105187-8a6c-4b33-ab31-e15382e741fe" />

### task2c.asm (sum of a range)

Same array, but it asks for a start and an end and only adds up that part. Before doing anything it checks that `1 <= start <= end <= 100`, and prints an error if not. The user types positions starting at 1 but the array indexes start at 0, so the loop starts at `start - 1` and keeps going while the index is less than `end`.

```nasm
mov  ebx, esi
dec  ebx                ; first index = start - 1
...
range_loop:
    add  edx, [array + ebx*4]
    inc  ebx
    cmp  ebx, edi
    jl   range_loop
```

I tried 1 to 100 (5050), 1 to 10 (55), 5 to 5 (5), and some bad ones like 10 to 5 and 0 to 5.

[valid range] <img width="662" height="124" alt="task2c" src="https://github.com/user-attachments/assets/78196030-258d-4d2b-bddc-e4f4a70e17a6" />

[invalid range] <img width="834" height="155" alt="task2c_error" src="https://github.com/user-attachments/assets/81374ad4-1d85-4b5c-b782-08cf785bfe5f" />


## Task 3: Makefile

The Makefile is in the root of the repo and points at the files in `src/`. The default target `all` builds all five programs.

There are three kinds of rule. One compiles `driver.c` with `gcc -m32`. One is a pattern rule that turns any `src/%.asm` into a `.o` with `nasm -f elf`, and that is also what builds `asm_io.o`. The last is a static pattern rule that links each program from its own `.o` plus `driver.o` and `asm_io.o`:

```make
$(PROGS): %: $(SRC)/%.o $(COMMON)
	$(CC) $(CFLAGS) $^ -o $@
```

That way I don't need a separate link rule for each program, and `driver.o` and `asm_io.o` only get built once and then shared. `clean` and `all` are marked `.PHONY` since they aren't real files.

If I run `make` a second time it says there is nothing to do, and if I change one `.asm` file only that program gets rebuilt.

[make output] <img width="643" height="70" alt="make_output" src="https://github.com/user-attachments/assets/d9b60e13-0449-46ff-bafe-2b7c831e17a4" />

[make after changing one file]  <img width="954" height="647" alt="make_after_changing_1file" src="https://github.com/user-attachments/assets/90415911-f04e-4bb1-87af-d6c335952b24" />
