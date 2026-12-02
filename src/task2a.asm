%include "asm_io.inc"

%define MIN     50
%define MAX     100
%define NAMELEN 64

segment .data
    prompt_name db "Enter your name: ", 0
    prompt_n    db "How many times should I greet you? ", 0
    greet1      db "Welcome, ", 0
    greet2      db "!", 0
    err_low     db "Error: the number must be greater than 50.", 0
    err_high    db "Error: the number must be less than 100.", 0

segment .bss
    name resb NAMELEN

segment .text
    global asm_main
asm_main:
    enter 0,0
    pusha

    mov  eax, prompt_name
    call print_string
    mov  ebx, 0
read_name:
    call read_char
    cmp  al, 10
    je   name_done
    cmp  al, 0xFF
    je   name_done
    cmp  ebx, NAMELEN-1
    jge  read_name
    mov  [name + ebx], al
    inc  ebx
    jmp  read_name
name_done:
    mov  byte [name + ebx], 0

    mov  eax, prompt_n
    call print_string
    call read_int
    cmp  eax, MIN
    jle  too_small
    cmp  eax, MAX
    jge  too_big

    mov  esi, eax
greet_loop:
    mov  eax, greet1
    call print_string
    mov  eax, name
    call print_string
    mov  eax, greet2
    call print_string
    call print_nl
    dec  esi
    jnz  greet_loop
    jmp  done

too_small:
    mov  eax, err_low
    call print_string
    call print_nl
    jmp  done

too_big:
    mov  eax, err_high
    call print_string
    call print_nl

done:
    popa
    mov  eax, 0
    leave
    ret
