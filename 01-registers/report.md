# Lab 001 — x86-64 Registers, Stack Memory and Little-Endian Analysis Using GDB

## 1. Objective

The objective of this experiment is to investigate x86-64 registers
and stack operations using NASM and GDB. The experiment also aims
to examine memory addressing and observe how multi-byte values
are represented in little-endian byte order.

## 2. Environment

| Component | Specification |
|---|---|
| CPU Architecture | x86-64 |
| Operating System | Kali GNU/Linux Rolling 2026.2 |
| Linux Kernel | 6.19.14+kali-amd64 |
| Hypervisor | Microsoft Hyper-V |
| Assembler | NASM 3.01 |
| Debugger | GNU GDB 18.1 |
| Linker | GNU ld 2.47.50.20261212 |
| Assembly Syntax | Intel |
| Executable Format | ELF 64-bit |
| Byte Order | Little Endian |

## 3. Technical Background

### 3.1. Register Architecture

A processor register is a small, high-speed storage location
within the CPU. Registers temporarily store data, memory
addresses, and intermediate results during instruction execution.

In x86-64 architecture, RAX is a 64-bit general-purpose register.
EAX, AX, AH, and AL provide access to different portions of RAX.
Other register families include RBX, RCX, and RDX.

RAX provides access to all 64 bits, EAX to the lower 32 bits,
AX to the lower 16 bits, AH to bits 8–15, and AL to the lowest
8 bits.

In 64-bit mode, writing a value to EAX automatically clears
the upper 32 bits of RAX. Writing to AX, AH, or AL preserves
the unaffected bits.

### 3.2. Memory Addressing

A memory address identifies a specific location in memory.
Registers can hold memory addresses that are used to access
stored data.

In Intel assembly syntax, RBX refers to the value stored
in the register, while [RBX] refers to the memory location
addressed by that value.

An expression such as [RBX + 3] accesses memory at an address
three bytes beyond the address stored in RBX, without modifying
the register itself.

When a MOV instruction loads data from memory into a register,
the destination register determines the operand size.

### 3.3. Stack Operations

The stack is a region of memory used to store temporary data,
local variables, saved register values, function return
addresses, and certain function arguments.

The stack follows the Last In, First Out (LIFO) principle.
The RSP register holds the address of the top of the stack.

In x86-64 architecture, the stack grows towards lower memory
addresses. Executing PUSH RAX decrements RSP by 8 bytes
and stores the value of RAX at the new stack address.

Executing POP RBX reads an 8-byte value from the top of
the stack, stores it in RBX, and increments RSP by 8 bytes.

### 3.4. Little-Endian Byte Order

Endianness defines the order in which the bytes of multi-byte
values are stored in memory.

In little-endian byte order, the least significant byte is
stored at the lowest memory address. In big-endian byte order,
the most significant byte is stored at the lowest memory address.

The x86-64 architecture uses little-endian byte order for
multi-byte integer values.

In GDB, the command `x/8xb $rsp` examines eight individual
bytes in hexadecimal format, whereas `x/1xg $rsp` examines
the same eight bytes as a single 64-bit value.

Both commands access the same memory region but display its
contents using different unit sizes.

### 3.5. Instruction Execution and Debugging

GDB (GNU Debugger) is a debugging tool used to examine
program execution, CPU registers, and memory contents.

The RIP register is the instruction pointer that holds
the address of the next instruction to be executed.

The `starti` command starts a program and stops execution
before its first machine instruction. The `si` command
executes a single machine instruction.

The `p/x $rax` command displays the value of the RAX
register in hexadecimal format, while `x/1xg $rsp`
examines an eight-byte value in memory at the address
stored in RSP.

## 4. Experiment

### 4.1. Source Code

The complete assembly source code is available in [lab.asm](./lab.asm).

The program was designed to investigate register manipulation,
stack operations, memory addressing, and little-endian data
representation.

| Line | Instruction | Description |
|---|---|---|
| 6 | `mov rax, 0x1122334455667788` | Initializes RAX with a 64-bit hexadecimal value. |
| 7 | `push rax` | Pushes the value of RAX onto the stack. |
| 9 | `mov rbx, rsp` | Copies the stack pointer address into RBX. |
| 10 | `mov cx, [rbx + 1]` | Reads two bytes from memory at RBX + 1 into CX. |
| 11 | `mov dl, [rbx + 3]` | Reads one byte from memory at RBX + 3 into DL. |
| 13 | `mov al, 0xAA` | Replaces the lowest byte of RAX with 0xAA. |
| 14 | `mov [rbx], rax` | Writes the eight-byte value of RAX to memory at the address stored in RBX. |
| 16 | `pop rax` | Retrieves an eight-byte value from the stack into RAX. |

### 4.2. Build Process

The program is assembled using NASM and linked using GNU ld.

All build and debugging commands should be executed from
the `01-registers` directory.

#### Assembling

```bash
nasm -f elf64 -g -F dwarf lab.asm -o lab.o
```

This command converts the assembly source code into a 64-bit ELF
object file containing DWARF debugging information.

#### Linking

```bash
ld -o lab lab.o
```

The linker converts the object file into an executable ELF binary.

#### Build Verification

The generated files were inspected using the `file` command:

```bash
file lab.o lab
```

Output:

```text
lab.o: ELF 64-bit LSB relocatable, x86-64, version 1 (SYSV), with debug_info, not stripped
lab:   ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, with debug_info, not stripped
```

The output confirms that the object file and executable were
successfully generated for the x86-64 architecture and contain
debugging information.

### 4.3. Debugging Procedure

The executable was loaded into GDB and configured to use
Intel disassembly syntax.

```bash
gdb -q ./lab
```

```gdb
set disassembly-flavor intel
starti
x/i $rip
p/x $rax
p/x $rsp
p/x $rbx
```

The initial register state was recorded before executing
the first instruction. Subsequent instructions were executed
individually using the `si` command to observe changes in
register values and memory contents.

## 5. Observations

### 5.1. Initial Register State

| Register | Initial Value |
|---|---|
| RIP | `0x401000` |
| RAX | `0x0` |
| RBX | `0x0` |
| RSP | `0x7fffffffddf0` |

The program was stopped at the entry point `_start`
before executing the first instruction.

### 5.2. Register Initialization

The following instruction was executed:

```asm
mov rax, 0x1122334455667788
```

| Register | Before | After |
|---|---|---|
| RAX | `0x0` | `0x1122334455667788` |
| RBX | `0x0` | `0x0` |
| RSP | `0x7fffffffddf0` | `0x7fffffffddf0` |

The instruction successfully initialized RAX with a 64-bit
value without modifying RBX or RSP.

### 5.3. Stack Write and Little-Endian Representation

The following instruction was executed:

```asm
push rax
```

| Register | Before | After |
|---|---|---|
| RSP | `0x7fffffffddf0` | `0x7fffffffdde8` |
| RAX | `0x1122334455667788` | `0x1122334455667788` |

The stack memory was examined using GDB:

```gdb
(gdb) x/8xb $rsp
0x7fffffffdde8: 0x88 0x77 0x66 0x55 0x44 0x33 0x22 0x11

(gdb) x/1xg $rsp
0x7fffffffdde8: 0x1122334455667788
```

The PUSH instruction decremented RSP by eight bytes and
stored the value of RAX at the new stack address.

The observed byte sequence confirms little-endian data
representation. The original RAX value remained unchanged.

### 5.4. Stack Address Copying

```asm
mov rbx, rsp
```

Observed register values:

| Register | Value |
|---|---|
| RBX | `0x7fffffffdde8` |
| RSP | `0x7fffffffdde8` |

The MOV instruction copied the stack pointer address into
RBX without dereferencing it. No data memory access was
required for the register-to-register operation.

### 5.5. Memory Reading with Offsets

#### 16-bit Memory Read

```asm
mov cx, [rbx + 1]
```

Before executing the instruction, the target memory
address and its contents were examined:

```gdb
(gdb) p/x $rbx+1
$12 = 0x7fffffffdde9

(gdb) x/2xb $rbx+1
0x7fffffffdde9: 0x77 0x66
```

After executing the instruction:

```gdb
(gdb) p/x $cx
$13 = 0x6677

(gdb) p/x $rbx
$14 = 0x7fffffffdde8
```

The instruction read two consecutive bytes from memory
at RBX + 1. Due to little-endian byte order, the resulting
16-bit value was 0x6677.

The base address stored in RBX remained unchanged.

#### 8-bit Memory Read

```asm
mov dl, [rbx + 3]
```

The effective memory address and its contents were examined:

```gdb
(gdb) p/x $rbx+3
$15 = 0x7fffffffddeb

(gdb) x/1xb $rbx+3
0x7fffffffddeb: 0x55
```

After executing the instruction:

```gdb
(gdb) p/x $dl
$16 = 0x55
```

The instruction loaded a single byte into DL without
modifying RBX. Endianness does not affect the interpretation
of a single-byte value.

### 5.6. Partial Register Modification

```asm
mov al, 0xAA
```

Observed results:

```gdb
(gdb) p/x $al
$18 = 0xaa

(gdb) p/x $rax
$19 = 0x11223344556677aa

(gdb) x/1xg $rbx
0x7fffffffdde8: 0x1122334455667788
```

Writing to AL modified only the lowest eight bits of RAX
while preserving the remaining 56 bits.

The previously stored stack value remained unchanged.
This demonstrates that modifying a register does not
automatically update its previously stored copy in memory.

### 5.7. Memory Overwrite

The debugging session was restarted, and a breakpoint was
used to restore execution at line 14 of the source code.

```gdb
break lab.asm:14
run
```

The register values and stack contents were verified before
continuing the experiment.

```asm
mov [rbx], rax
```

Observed memory contents after execution:

```gdb
(gdb) x/8xb $rbx
0x7fffffffdde8: 0xaa 0x77 0x66 0x55 0x44 0x33 0x22 0x11

(gdb) x/1xg $rbx
0x7fffffffdde8: 0x11223344556677aa
```

The instruction overwrote eight bytes of memory at the
address stored in RBX with the current value of RAX.

The values of RAX, RBX, and RSP remained unchanged.

### 5.8. Stack Retrieval

```asm
pop rax
```

Observed results:

```gdb
(gdb) p/x $rax
$7 = 0x11223344556677aa

(gdb) p/x $rsp
$8 = 0x7fffffffddf0

(gdb) p/x $rbx
$9 = 0x7fffffffdde8

(gdb) x/1xg $rbx
0x7fffffffdde8: 0x11223344556677aa
```

The POP instruction incremented RSP by eight bytes,
restoring the original stack pointer address.

RAX contained the previously stored stack value.
The memory contents remained accessible through RBX,
demonstrating that POP does not erase the retrieved data.

Since RAX already contained the same value before POP was
executed, this observation alone does not independently
demonstrate a change in the destination register.

## 6. Findings

1. PUSH decrements RSP by eight bytes, while POP increments
   RSP by eight bytes when operating on 64-bit registers.

2. The x86-64 architecture stores multi-byte integer values
   in little-endian byte order.

3. For the tested MOV instructions, the register operand
   determines the number of bytes read from or written
   to memory..

4. Writing to AL modifies the lowest eight bits of RAX
   while preserving the remaining 56 bits.

5. POP does not erase the retrieved data from stack memory.

6. Copying a register value into memory creates a separate
   stored copy that is not automatically updated by
   subsequent register modifications.

## 7. Security Relevance

Understanding CPU registers, stack operations, and memory
addressing is essential for reverse engineering and
vulnerability analysis.

Using GDB, security researchers can examine program execution,
inspect register states, and analyze memory contents at the
instruction level.

These fundamental skills provide a foundation for identifying
memory corruption, analyzing software crashes, and studying
memory-related vulnerabilities.

## 8. Conclusion

The objective of this experiment was successfully achieved.
The experiment confirmed fundamental aspects of x86-64 register
architecture, stack operations, memory addressing, and
little-endian data representation.

Practical experience was gained in examining program execution,
CPU registers, and memory contents using GDB.

These skills provide a foundation for further research in
reverse engineering, vulnerability analysis, and binary security.
