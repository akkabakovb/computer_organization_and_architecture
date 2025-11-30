// Program 11: Fibonacci numbers
//
// You are given the n-th index number for a Fibonacci number.
// Recursively calculate the Fibonacci number for the given index.

//-----------------------------------------------------------------------------
// Fibonacci index
.equ  index, 30

//-----------------------------------------------------------------------------
.global _start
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

_start:
    // create a frame for main and preserve LR and FP registers on the stack
    push lr, fp
    mov fp, sp
    // set up the argument X0 for a call to the fibonacci function
    mov x0, #index
    // call the fibonacci function and get the returned integer result in X0
    bl fibonacci
    // call the itoa function and convert the integer into a string
    ldr x1, =outstr
    push x1, xzr
    bl itoa
    pop x1, xzr
    // call the nullwrite function and print the string to stdout
    mov x0, x1
    bl nullwrite
    // restore the LR and FP registers from the stack frame
    pop lr, fp
    // exit back to the operating system
    mov x8, #93
    mov x0, #0
    svc 0
.data
outstr:     .fill   32       // output buffer of 32 characters for large numbers

// end of file
