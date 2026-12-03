.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #2
mov x2, #4
ldr x3, =1099511627776
CALL insert
EXPECT x0, 3
EXPECT_ARRAY array, expected, 3
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad -9223372036854775808, 9223372036854775807, 77, 77
after: .quad 0x12345678
expected: .quad -9223372036854775808, 1099511627776, 9223372036854775807, 77

.section .note.GNU-stack,"",@progbits
