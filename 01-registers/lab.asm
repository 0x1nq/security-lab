global _start

section .text

_start:
    mov rax, 0x1122334455667788
    push rax

    mov rbx, rsp
    mov cx, [rbx + 1]
    mov dl, [rbx + 3]

    mov al, 0xAA
    mov [rbx], rax

    pop rax

    mov rax, 60
    mov rdi, 0
    syscall
