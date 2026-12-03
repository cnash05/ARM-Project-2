.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #4
mov x2, #2
CALL shift_right
EXPECT_ARRAY array, expected, 6
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad -8, -3, 0, 4, 10, 55
after: .quad 0x12345678
expected: .quad -8, -3, 0, 4, 10, 55

.section .note.GNU-stack,"",@progbits
