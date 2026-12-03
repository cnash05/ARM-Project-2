// Insert 5, then delete 0; update demo_length after each success; return 0.
.text
.global main
.type main, %function
main:
    // TODO: replace this branch with your implementation.
    b not_implemented
.size main, .-main
.section .note.GNU-stack,"",@progbits

.data
.balign 8
.global demo_array, demo_length, demo_capacity
demo_array: .quad -4, 0, 9, 0, 0, 0, 0, 0
demo_length: .quad 3
demo_capacity: .quad 8
