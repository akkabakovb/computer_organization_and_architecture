.global pow
.text
pow:
    stp lr, fp, [sp, -16]!    // push link register and frame pointer onto the stack
    mov fp, sp     // copy the address of the stack pointer into the frame pointer register
    mov x1, #10    // load base = 10
    mov x2, #1     // load the result = 1

1:
    cmp x0, #0     // is the exponent 0 (argument x0)
    b.eq 2f
    mul x2, x2, x1 // multiply result by base: 10
    sub x0, x0, #1 // decrement exponent
    b 1b
2:
    mov x0, x2     // move the result into output register
    ldp lr, fp, [sp], 16     // pop link register and frame pointer from the stack
    br lr
