// x0=array, x1=from, x2=to; move [from,to) one slot right, copying backward.
.text
.global shift_right
.type shift_right, %function
shift_right:
        // x0 = array, x1 = from, x2 = to
    // Leaf procedure. Copies BACKWARD so no value is overwritten
    // before it is read: for i = to-1 down to from, array[i+1] = array[i].
    sub     x9, x2, #1          // i = to - 1 (last source index)
.Lloop:
    cmp     x9, x1              // compare i with from
    b.lt   .Ldone              // stop once i < from (also covers from >= to)
    lsl     x10, x9, #3         // x10 = i * 8
    add     x10, x0, x10        // x10 = address of array[i]
    ldur    x11, [x10, #0]      // x11 = array[i]
    stur    x11, [x10, #8]    // array[i+1] = x11 (the next slot)
    sub     x9, x9, #1          // move i toward from
    b       .Lloop
.Ldone:
    ret
.size shift_right, .-shift_right
.section .note.GNU-stack,"",@progbits
