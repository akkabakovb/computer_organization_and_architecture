// Program 10: Factorials
//
// A program that calculates 9! and prints the number to stdout.
//
// Registers Usage:
//      X0: total
//      X1: current number
// Push macro to load registers on stack
// Push macro to load registers on stack
.macro push xn0, xn1
    sub sp, sp, #16            // Allocate space on the stack
    stp \xn0, \xn1, [sp]       // Store xn0 and xn1 at [sp]
.endm

// Pop macro to restore registers
.macro pop xn0, xn1
    ldp \xn0, \xn1, [sp]       // Load xn0 and xn1 from [sp]
    add sp, sp, #16            // Deallocate space on the stack
.endm


// Factorial main routine

// Factorial beginning number
.equ    maxnum,   9
.global _start
.text

_start:
    // create a frame for main and preserve LR and FP registers on the stack
    push lr, fp                    //push link register and frame pointer onto the stack
    mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
    // prepare and call the factorial function with maxnum as argument in X0
    mov x0, #maxnum                //load argument into x0 register
    bl factorial                   //call function
    // call the itoa function to convert the integer result to a char string
    ldr x1, =outstr                //load second argument (output string's address)
    push x0, x1                    //to call function 'itoa'
    bl itoa
    pop x0, x1
    mov x0, x1                     //load argument
    // call the nullwrite function to write the string to the screen
    bl nullwrite
    // restore the LR and FP registers from the stack frame
    pop lr, fp
    // exit back to the operating system
    mov x8, #93
    mov x0, #0
    svc 0

//-----------------------------------------------------------------------------
// Factorial function subroutine

factorial:
    // create a new frame and preserve the LR and FP registers on the stack
    push lr, fp                    //push link register and frame pointer onto the stack
    mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
    // push the caller's argument X0 (recursion value) onto the stack frame
    push x0, xzr
    // test recursion value for 1; on 1 branch to fact_exit
    cmp x0, #1
    b.eq fact_exit
    // prepare to call factorial function again with value minus 1
    sub x0, x0, #1
    bl factorial
    mov x1, x0
    // load the caller's argument (recursion value) from the stack frame
    pop x0, xzr
    pop lr, fp
    // multiply the called function's returned value X0 with the argument
    mul x0, x1, x0
    br lr
fact_exit:
    // restore the LR and FP registers from the stack frame
    pop x0, xzr
    pop lr, fp
    // return back to the caller function
    br lr



.data
outstr:
  .fill  16   // 16 bytes or character spaces for holding the string buffer
