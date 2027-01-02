# Lab 002 — C Pointer Semantics and Memory Addressing Using GDB

## 1. Objective

The objective of this experiment is to investigate C pointers,
memory addressing, and dereferencing. The experiment also
examines memory modification using GDB and how pointer
operations are represented in assembly language.

## 2. Environment

| Component | Specification |
|---|---|
| CPU Architecture | x86_64 |
| Operating System | Kali GNU/Linux Rolling 2026.2 |
| Linux Kernel | 6.19.14+kali-amd64 |
| Hypervisor |Microsoft Hyper-V |
| Compiler | GCC 16.2.0 (Debian 16.2.0-5) |
| Debugger | GNU GDB 18.1 |
| Executable Format | ELF 64-bit |
| Pointer Size | 8 bytes |
| Integer Size (int) | 4 bytes |
| Byte Order | Little Endian |

## 3. Experiment

### 3.1. Source Code and Build Process

The complete source code is available in [lab.c](./lab.c).

All compilation and debugging commands were executed
from the `02-pointers` directory.

- `int value = 0x11223344;` initializes a local integer.
- `int *ptr = &value;` initializes a pointer with the address
  of the integer.
- `*ptr = 0x55667788;` modifies the integer through the pointer.

The program was compiled using:

```bash
gcc -g -O0 -Wall -Wextra lab.c -o lab
```

| Parameter | Description |
|---|---|
| gcc | Invokes the GNU Compiler Collection driver. |
| -g | Generates debugging information. |
| -O0 | Disables optimization. |
| -Wall | Enables a broad set of common warnings. |
| -Wextra | Enables additional warnings. |
| lab.c | Specifies the input source file. |
| -o lab | Specifies the output executable name. |

### 3.2. Memory Analysis

The `next` command was used to execute the assignment.
Absolute memory addresses may differ between executions.

The program was examined using GDB:

```bash
gdb -q ./lab
```

```gdb
set disassembly-flavor intel
break lab.c:8
run
```

The variable and pointer were inspected before and after
executing the dereferenced assignment.

```c
*ptr = 0x55667788;
```

| Expression | Before assignment | After assignment |
|---|---|---|
| `value` | `0x11223344` | `0x55667788` |
| `&value` | `0x7fffffffdd24` | `0x7fffffffdd24` |
| `ptr` | `0x7fffffffdd24` | `0x7fffffffdd24` |
| `*ptr` | `0x11223344` | `0x55667788` |
| `sizeof(ptr)` | 8 bytes | 8 bytes |
| `sizeof(*ptr)` | 4 bytes | 4 bytes |

The value stored in memory was modified through the pointer,
while the address stored in `ptr` remained unchanged.

The pointer size and the size of the referenced integer were
measured before the assignment. Both sizes remain unchanged
because the assignment does not alter their types.

### 3.3. Byte-Level Memory Analysis

#### Before modification

```gdb
(gdb) x/4xb &value
0x7fffffffdd24: 0x44 0x33 0x22 0x11

(gdb) x/8xb &ptr
0x7fffffffdd28: 0x24 0xdd 0xff 0xff 0xff 0x7f 0x00 0x00
```

#### After modification

```gdb
(gdb) x/4xb &value
0x7fffffffdd24: 0x88 0x77 0x66 0x55

(gdb) x/8xb &ptr
0x7fffffffdd28: 0x24 0xdd 0xff 0xff 0xff 0x7f 0x00 0x00
```

The observed memory representation confirms little-endian
byte order.

The eight bytes representing the pointer remained unchanged,
while the four bytes representing the referenced integer
were modified.


## 4. Assembly Analysis

The compiled main function was disassembled using GDB:

```gdb
disassemble /s main
```

### 4.1. C to Assembly Mapping

```asm
mov DWORD PTR [rbp-0xc], 0x11223344

lea rax, [rbp-0xc]
mov QWORD PTR [rbp-0x8], rax

mov rax, QWORD PTR [rbp-0x8]
mov DWORD PTR [rax], 0x55667788
```

| Instruction | Description |
|---|---|
| `mov DWORD PTR [rbp-0xc], 0x11223344` | Initializes the four-byte integer in stack memory. |
| `lea rax, [rbp-0xc]` | Computes the effective address of the integer and stores it in RAX without reading memory. |
| `mov QWORD PTR [rbp-0x8], rax` | Stores the eight-byte address in the pointer variable. |
| `mov rax, QWORD PTR [rbp-0x8]` | Loads the address stored in the pointer into RAX. |
| `mov DWORD PTR [rax], 0x55667788` | Writes a new four-byte value to the memory addressed by RAX. |

## 5. Findings

1. In the tested x86-64 environment, pointers occupy
   eight bytes, while the size of the referenced object
   depends on its data type.

2. LEA computes an effective address without accessing
   memory, while MOV can perform memory read and write
   operations.

3. Modifying an object through a dereferenced pointer
   does not change the address stored in the pointer.

4. The memory operand size determines the number of
   bytes written during a memory write operation.

## 6. Security Relevance

Understanding pointers and memory operations is important
for vulnerability analysis and reverse engineering.

Using GDB and assembly analysis, security researchers can
investigate how programs access memory and identify
memory-related errors.

## 7. Conclusion

The objective of this experiment was achieved.

The experiment demonstrated how pointers and dereferencing
operate in C and how these operations are represented in
x86-64 assembly instructions.

Practical experience was gained in examining memory contents,
pointer values, and compiled instructions using GDB.

These skills provide a foundation for further research in
reverse engineering and vulnerability analysis.
