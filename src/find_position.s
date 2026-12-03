// x0=array, x1=length, x2=value -> x0=lower-bound index.
.text
.global find_position
.type find_position, %function
find_position:
        // x0 = array, x1 = length, x2 = target value
    // Leaf procedure: only scratch registers, no stack frame.
    mov     x9, #0              // x9 = index i, start at 0
.Lloop:
    cmp     x9, x1              // check index against length FIRST
    b.ge   .Ldone              // no elements left: stop (i equals length)
    lsl     x10, x9, #3       // x10 = i * 8 (byte offset of element i)
    add     x10, x0, x10        // x10 = address of array[i]
    ldur    x11, [x10, #0]      // x11 = array[i]
    cmp     x11, x2             // compare element with target (signed)
    b.ge   .Ldone              // found first element >= target: stop
    add     x9, x9, #1          // i = i + 1
    b       .Lloop
.Ldone:
    mov     x0, x9              // return the index
    ret
.size find_position, .-find_position
.section .note.GNU-stack,"",@progbits
