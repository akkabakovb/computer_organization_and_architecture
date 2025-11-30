// Fibonacci function
//
// calculate the Fibonacci number for the n-th index number.
// Recursively calculate the previous Fibonacci number pair for the given index.
//
//  incoming registers:
//    x0:  index number, n

//  returning registers:
//    x0:  fibonacci number f_n
//    x1:  fibonacci number f_n-1

.global fibonacci
.text

//-----------------------------------------------------------------------------
// Macros for common stack operations
//
// Examples: using push and pop to preserve the link register and frame pointer
//   push  lr  fp
//   pop   lr  fp

// push operand
.macro      push    xn0,    xn1
    stp     \xn0,   \xn1,   [sp, -16]!
.endm

// pop operand
.macro      pop     xn0,    xn1
    ldp     \xn0,   \xn1,   [sp], 16
.endm

//-----------------------------------------------------------------------------

fibonacci:
    // create a new frame and preserve the LR and FP registers on the stack
    push lr, fp
    mov fp, sp
    // if (n <= 1 ) then set X0 = 1 and X1 = 0
    cmp x0, #1
    b.gt recursion
    mov x0, #1
    mov x1, #0
    pop lr, fp
    br lr


recursion:
    // else call
    sub x0, x0, #1
    bl fibonacci
addition:
    mov x2, x0
    add x0, x2, x1
    mov x1, x2
    pop lr, fp
    br lr
