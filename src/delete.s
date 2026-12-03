// x0=array, x1=length, x2=value -> x0=new length/-1 missing.
.text
.global delete
.type delete, %function
delete:
        // x0 = array, x1 = length, x2 = value
    // Calls find_position and shift_left, so it needs a stack frame.
    // Frame: x29/x30 + x19-x22 = 6 registers -> 48 bytes (multiple of 16).
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]

    // Callee-saved registers keep these values across bl calls.
    mov     x19, x0             // x19 = array
    mov     x20, x1             // x20 = length
    mov     x21, x2             // x21 = value

    // index = find_position(array, length, value)
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    bl      find_position
    mov     x22, x0             // x22 = index

    // Missing if index >= length (also covers an empty array: never read it).
    cmp     x22, x20
    b.ge    .Lmissing
    lsl     x9, x22, #3
    add     x9, x19, x9
    ldur    x10, [x9, #0]       // x10 = array[index]
    cmp     x10, x21            // is it the value we want to delete?
    b.ne   .Lmissing           // not the same -> missing

    // Close the gap: shift_left(array, index + 1, length)
    mov     x0, x19
    add     x1, x22, #1       // from = index + 1
    mov     x2, x20             // to = length
    bl      shift_left

    sub     x0, x20, #1       // return new length
    b       .Lreturn

.Lmissing:
    mov     x0, #-1             // value not found

.Lreturn:
    // Epilogue: restore in reverse order.
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret
.size delete, .-delete
.section .note.GNU-stack,"",@progbits
