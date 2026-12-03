// Insert 5, then delete 0; update demo_length after each success; return 0.
.text
.global main
.type main, %function
main:
        // Calls insert and delete, so save x29/x30 (16 bytes, aligned).
    // Nothing else needs to survive the calls: demo_length is reloaded
    // from memory each time.
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp

    // length = insert(demo_array, demo_length, demo_capacity, 5)
    ldr     x0, =demo_array         // argument 1: array address
    ldr     x9, =demo_length
    ldur    x1, [x9, #0]            // argument 2: current length
    ldr     x9, =demo_capacity
    ldur    x2, [x9, #0]            // argument 3: capacity
    mov     x3, #5                // argument 4: value to insert
    bl      insert
    cmp     x0, #0
    b.lt    .Lafter_insert          // negative = error: keep old length
    ldr     x9, =demo_length        // reload: x9 may be changed by the call
    stur    x0, [x9, #0]            // demo_length = new length
.Lafter_insert:

    // length = delete(demo_array, demo_length, 0)
    ldr     x0, =demo_array         // argument 1: array address
    ldr     x9, =demo_length
    ldur    x1, [x9, #0]            // argument 2: current length
    mov     x2, #0                // argument 3: value to delete
    bl      delete
    cmp     x0, #0
    b.lt    .Lafter_delete          // negative = error: keep old length
    ldr     x9, =demo_length
    stur    x0, [x9, #0]            // demo_length = new length
.Lafter_delete:

    mov     x0, #0                  // main returns 0
    ldp     x29, x30, [sp], #16
    ret
.size main, .-main
.section .note.GNU-stack,"",@progbits

.data
.balign 8
.global demo_array, demo_length, demo_capacity
demo_array: .quad -4, 0, 9, 0, 0, 0, 0, 0
demo_length: .quad 3
demo_capacity: .quad 8
