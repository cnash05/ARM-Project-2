.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #3
ldr x2, =1099511627776
CALL find_position
EXPECT x0, 2
EXPECT_ARRAY array, expected, 3

    b test_pass
.data
.balign 8
array: .quad -9223372036854775808, 0, 9223372036854775807
expected: .quad -9223372036854775808, 0, 9223372036854775807

.section .note.GNU-stack,"",@progbits
