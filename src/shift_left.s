// x0=array, x1=from, x2=to; move [from,to) one slot left, copying forward.
.text
.global shift_left
.type shift_left, %function
shift_left:
        // x0 = array, x1 = from, x2 = to
    // Leaf procedure. Copies FORWARD so no value is overwritten
    // before it is read: for i = from up to to-1, array[i-1] = array[i].
    mov     x9, x1              // i = from (first source index)
.Lloop:
    cmp     x9, x2              // compare i with to
    b.ge   .Ldone              // stop once i >= to (also covers from >= to)
    lsl     x10, x9, #3         // x10 = i * 8
    add     x10, x0, x10        // x10 = address of array[i]
    ldur    x11, [x10, #0]      // x11 = array[i]
    stur    x11, [x10, #-8]    // array[i-1] = x11 (the previous slot)
    add     x9, x9, #1          // move i toward to
    b       .Lloop
.Ldone:
    ret
.size shift_left, .-shift_left
.section .note.GNU-stack,"",@progbits
