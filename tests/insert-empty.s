.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #0
mov x2, #4
ldr x3, =7
CALL insert
EXPECT x0, 1
EXPECT_ARRAY array, expected, 1
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad 77, 77, 77, 77
after: .quad 0x12345678
expected: .quad 7, 77, 77, 77

.section .note.GNU-stack,"",@progbits
