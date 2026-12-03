.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #3
ldr x2, =99
CALL delete
EXPECT x0, -1
EXPECT_ARRAY array, expected, 3
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad -3, 0, 8
after: .quad 0x12345678
expected: .quad -3, 0, 8

.section .note.GNU-stack,"",@progbits
