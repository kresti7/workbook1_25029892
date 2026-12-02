%include "asm_io.inc"

%define SIZE 100

segment .data
    msg db "Sum of the array is: ", 0

segment .bss
    array resd SIZE

segment .text
    global asm_main
asm_main:
    enter 0,0
    pusha

    mov  ebx, 0
fill_loop:
    lea  eax, [ebx + 1]
    mov  [array + ebx*4], eax
    inc  ebx
    cmp  ebx, SIZE
    jl   fill_loop

    mov  edx, 0
    mov  ebx, 0
sum_loop:
    add  edx, [array + ebx*4]
    inc  ebx
    cmp  ebx, SIZE
    jl   sum_loop

    mov  eax, msg
    call print_string
    mov  eax, edx
    call print_int
    call print_nl

    popa
    mov  eax, 0
    leave
    ret
