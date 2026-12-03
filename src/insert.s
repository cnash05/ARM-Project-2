// x0=array, x1=length, x2=capacity, x3=value -> x0=new length/-1 duplicate/-2 full.
.text
.global insert
.type insert, %function
insert:
        // x0 = array, x1 = length, x2 = capacity, x3 = value
    // Calls find_position and shift_right, so it needs a stack frame.
    // Frame: x29/x30 + x19-x23 = 7 registers -> 64 bytes (multiple of 16).
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    str     x23, [sp, #48]

    // Callee-saved registers keep these values across bl calls.
    mov     x19, x0             // x19 = array
    mov     x20, x1             // x20 = length
    mov     x21, x2             // x21 = capacity
    mov     x22, x3             // x22 = value

    // index = find_position(array, length, value)
    mov     x0, x19
    mov     x1, x20
    mov     x2, x22            // argument 3: the value to search for
    bl      find_position
    mov     x23, x0             // x23 = index

    // Duplicate check, only if index < length (never read past the end).
    cmp     x23, x20
    b.ge    .Lcheck_full
    lsl     x9, x23, #3
    add     x9, x19, x9
    ldur    x10, [x9, #0]       // x10 = array[index]
    cmp     x10, x22            // is it the same value?
    b.eq   .Lduplicate         // equal -> duplicate

.Lcheck_full:
    cmp     x20, x21            // compare length with capacity
    b.ge   .Lfull              // no free slot -> full

    // Open the slot: shift_right(array, index, length)
    mov     x0, x19
    mov     x1, x23            // from = index
    mov     x2, x20            // to = length
    bl      shift_right

    // array[index] = value
    lsl     x9, x23, #3
    add     x9, x19, x9
    stur    x22, [x9, #0]

    add     x0, x20, #1         // return new length = length + 1
    b       .Lreturn

.Lduplicate:
    mov     x0, #-1             // duplicate
    b       .Lreturn
.Lfull:
    mov     x0, #-2             // full

.Lreturn:
    // Epilogue: restore in reverse order.
    ldr     x23, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret
.size insert, .-insert
.section .note.GNU-stack,"",@progbits
