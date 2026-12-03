.include "support/test.inc"
.text
.global _start
_start:
CALL main
EXPECT x0, 0
EXPECT_MEM demo_length, 0, 3
EXPECT_ARRAY demo_array, expected, 3

    b test_pass
.data
.balign 8
expected: .quad -4,5,9

.section .note.GNU-stack,"",@progbits
