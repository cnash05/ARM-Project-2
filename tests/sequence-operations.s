.include "support/test.inc"
.text
.global _start
_start:
ldr x0, =array
mov x1, #0
mov x2, #5
mov x3, #7
CALL insert
EXPECT x0, 1
mov x1, x0
ldr x0, =array
mov x2, #5
mov x3, #-3
CALL insert
EXPECT x0, 2
mov x1, x0
ldr x0, =array
mov x2, #5
mov x3, #4
CALL insert
EXPECT x0, 3
mov x1, x0
ldr x0, =array
mov x2, #7
CALL delete
EXPECT x0, 2
EXPECT_ARRAY array, expected, 2
EXPECT_MEM before, 0, 0x12345678
EXPECT_MEM after, 0, 0x12345678

    b test_pass
.data
.balign 8
before: .quad 0x12345678
array: .quad 0,0,0,0,0
after: .quad 0x12345678
expected: .quad -3,4

.section .note.GNU-stack,"",@progbits
