# Assembler directives in Lab 2

Directives tell GNU's assembler how to organize code and data and what
information to give the linker and debugger. Keep the lines around each
starter function and put your instructions under the function label.

## Around a function

```asm
.text
.global return_zero
.type return_zero, %function
return_zero:
    mov x0, #0
    ret
.size return_zero, .-return_zero
.section .note.GNU-stack,"",@progbits
```

| Line | What it does |
| --- | --- |
| `.text` | Selects the code section. |
| `.global return_zero` | Lets the linker resolve calls from other files, including the test harness. |
| `.type return_zero, %function` | Marks the symbol as a function for tools such as GDB. |
| `.size return_zero, .-return_zero` | Records the function's length. The dot is the current position, so subtracting the function's starting address gives the number of bytes. |
| `.section .note.GNU-stack,"",@progbits` | Marks the file as needing no executable stack. Keep the supplied line as written. |

`return_zero:` is a label that names the address of the next instruction.
Use plain labels such as `search_loop:` as branch targets. A label used
within one source file needs no `.global` declaration.

## Around the demo data in `src/main.s`

| Line | What it does |
| --- | --- |
| `.data` | Selects writable storage with supplied starting values. |
| `.balign 8` | Aligns the following data to an 8-byte boundary. |
| `.quad` | Stores one 8-byte integer per value. The eight values under `demo_array` reserve eight slots. `demo_length` and `demo_capacity` each occupy another eight bytes. |
| `.global demo_array, demo_length, demo_capacity` | Lets other files refer to these labels by name. The integration test uses the array and length labels. |

`demo_length` starts at 3 and `demo_capacity` is 8. Only the first three
slots are active at the start. The remaining zeros represent unused storage.
A zero inside the active prefix is an ordinary array value.

`ldr x0, =demo_array` is assembler shorthand for loading the array's
**address**. After that, `ldr x9, [x0, #8]` loads the **value** in slot 1.
If `x10` holds an index, `ldr x9, [x0, x10, lsl #3]` reads that slot by
multiplying the index by 8 to get a byte offset.

In the supplied tests and runtime, `.include` reads another assembly file,
`.macro` and `.endm` define reusable blocks, and `.equ` names a constant.
The runtime uses `.section .rodata` for read-only data and `.ascii` for
text bytes. Some tests use `.skip` to reserve a number of bytes.
