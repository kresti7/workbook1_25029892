%include "asm_io.inc"

%define SIZE 100

segment .data
    prompt_lo db "Enter start of range (1-100): ", 0
    prompt_hi db "Enter end of range (1-100): ", 0
    err_msg   db "Error: need 1 <= start <= end <= 100.", 0
    msg1      db "Sum of elements ", 0
    msg2      db " to ", 0
    msg3      db " is: ", 0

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

    mov  eax, prompt_lo
    call print_string
    call read_int
    mov  esi, eax
    mov  eax, prompt_hi
    call print_string
    call read_int
    mov  edi, eax

    cmp  esi, 1
    jl   bad_range
    cmp  edi, SIZE
    jg   bad_range
    cmp  esi, edi
    jg   bad_range

    mov  ebx, esi
    dec  ebx
    mov  edx, 0
range_loop:
    add  edx, [array + ebx*4]
    inc  ebx
    cmp  ebx, edi
    jl   range_loop

    mov  eax, msg1
    call print_string
    mov  eax, esi
    call print_int
    mov  eax, msg2
    call print_string
    mov  eax, edi
    call print_int
    mov  eax, msg3
    call print_string
    mov  eax, edx
    call print_int
    call print_nl
    jmp  done

bad_range:
    mov  eax, err_msg
    call print_string
    call print_nl

done:
    popa
    mov  eax, 0
    leave
    ret
