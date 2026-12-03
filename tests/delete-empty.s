.include "support/test.inc"
.text
.global _start
_start:
mov x0, #0
mov x1, #0
ldr x2, =1
CALL delete
EXPECT x0, -1
EXPECT_ARRAY array, expected, 0
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array:
after: .quad 0x12345678
expected: .skip 8

.section .note.GNU-stack,"",@progbits
