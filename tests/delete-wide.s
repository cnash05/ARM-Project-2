.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #3
ldr x2, =-9223372036854775808
CALL delete
EXPECT x0, 2
EXPECT_ARRAY array, expected, 2
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad -9223372036854775808, 0, 9223372036854775807
after: .quad 0x12345678
expected: .quad 0, 9223372036854775807

.section .note.GNU-stack,"",@progbits
