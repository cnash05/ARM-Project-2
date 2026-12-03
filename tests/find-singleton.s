.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #1
ldr x2, =8
CALL find_position
EXPECT x0, 1
EXPECT_ARRAY array, expected, 1

    b test_pass
.data
.balign 8
array: .quad 7
expected: .quad 7

.section .note.GNU-stack,"",@progbits
