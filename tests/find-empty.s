.include "support/test.inc"
.text
.global _start
_start:
mov x0, #0
mov x1, #0
ldr x2, =5
CALL find_position
EXPECT x0, 0
EXPECT_ARRAY array, expected, 0

    b test_pass
.data
.balign 8
array: .skip 8
expected: .skip 8

.section .note.GNU-stack,"",@progbits
