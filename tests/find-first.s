.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #3
ldr x2, =-5
CALL find_position
EXPECT x0, 0
EXPECT_ARRAY array, expected, 3

    b test_pass
.data
.balign 8
array: .quad -5, 0, 9
expected: .quad -5, 0, 9

.section .note.GNU-stack,"",@progbits
