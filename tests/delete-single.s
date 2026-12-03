.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #1
ldr x2, =7
CALL delete
EXPECT x0, 0
EXPECT_ARRAY array, expected, 0
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad 7
after: .quad 0x12345678
expected: .skip 8

.section .note.GNU-stack,"",@progbits
