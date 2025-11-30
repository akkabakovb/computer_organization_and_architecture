// shuffle function and support functions and macros
// functions:
//   shuffle
//   rand_int
//   swap
// macros:
//   push
//   pop
//   modulo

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

// begin function shuffle
// the Fisher-Yates algorithm for an unbiased shuffling of n items
// uses the concept of random permutations
//
// input arguments:
//   X0 - starting address of an array of bytes, a[n]
//   X1 - number of elements in the array, n

.global shuffle
.text

shuffle:
   // create stack frame and preserve LR, FP, and any important registers
   push lr, fp                    //push link register and frame pointer onto the stack
   mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
   // initialize a for-loop: for(int i = n - 1; i > 0; i--)
   sub x2, x1, #1                 // X2   -    i = n-1
shuf_for_loop:
   // test for-loop exit condition ( i <= 0 )
   cmp x2, xzr
   b.le shuf_exit
   // call function random_int: j = random_int( i + 1 );
   push x0, x1
   push x2, xzr
   add x0, x2, #1
   bl random_int
   mov x3, x0             // X3 = j
   pop x2, xzr
   pop x0, x1
   // call function swap: swap( a[], i, j );
   push x0, x1
   push x2, x3
   mov x1, x2
   mov x2, x3
   bl swap
   pop x2, x3
   pop x0, x1
   // update for-loop counter and branch back to test exit condition
   sub x2, x2, #1
   bl shuf_for_loop

shuf_exit:
   // restore LR, FP, and others, then delete stake frame
   pop lr, fp
   // return to calling function
   br lr

// end of function shuffle

//-----------------------------------------------------------------------------

// begin function swap
//
// input arguments:
//   X0 - starting address of an array of bytes, a[n]
//   X1 - array index i
//   X2 - array index j
// warning: X3 is not preserved, but used to store temporary data

.global swap
.text

swap:
   //push lr, fp
   //mov fp, sp
   // exchange a[i] and a[j]
   add x1, x0, x1	 // X1 = address of a[i]
   ldrb w3, [x1]         // W3 = a[i]
   add x2, x0, x2	 // X2 = address of a[j]
   ldrb w4, [x2]         // W4 = a[j]
   strb w4, [x1]         // a[i] = W4
   strb w3, [x2]         // a[j] = W3
   // return to calling function
   //pop lr, fp
   br lr

// end of function swap

//-----------------------------------------------------------------------------

// macro for modulo operator
//   x7 = x4 % x5
// inputs:  x4 = dividend, x5 = divisor
// outputs: x6 = quotient, x7 = remainder
.macro  modulo
    udiv    x6, x4, x5          // x6 = x4 / x5
    msub    x7, x6, x5, x4      // x7 = x4 - x6 * x5
.endm

//-----------------------------------------------------------------------------

// begin function random_int
// a random integer algorithm that generates a uniformly distributed
// random number in the range of 0 to k-1
//
// input argument:
//   X0 - random number upper bound, k
//
// returned output:
//   X0 - a random number between 0 and k-1

// function uses two-byte random integers from the linux kernel

.equ   RAND_MAX,    0xffff

random_int:
   // create stack frame and preserve LR, FP, and any important registers
   push lr, fp                    //push link register and frame pointer onto the stack
   mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
   // protect input k (reg X0) by moving to X9
   mov x9, x0
   // calculate an upper limit for equally likely random integers,
   //   upper limit = RAND_MAX - RAND_MAX % k
   ldr  x4,  =RAND_MAX   // set dividend with RAND_MAX
   mov  x5,  x9         // set divisor with k, the upper bound
   modulo               // perform modulo operation
   sub  x10, x4,  x7    // calculate upper limit and save in X10

rand_loop:
   // a do-while loop that repeats if random integer >= the upper limit
   // use the system call to get two-byte random integer
   ldr x0, =rand_buffer               //load the address of the buffer into X0
   mov x1, #2                         //the number of bytes to read (2) in X1
   mov x2, #0                        //set flags to 0 in X2
   mov x8, #278          //syscall number for getrandom
   svc 0                //make the syscall
   ldr x0, =rand_buffer               //load the address of the buffer into X0
rand_break:
   ldrh w6, [x0]
   // compare the two-byte random integer with the upper limit (in x10)
   //uxtw x6, w6
   cmp x6, x10
   // branch back to rand_loop on random integer >= the upper limit
   b.ge rand_loop
rand_exit:
   // calculate random number (range 0 to k-1) from random integer
   //     random number = random integer % k
   mov  x4,  x6         // set dividend with random integer
   mov  x5,  x9         // set divisor with k, the upper bound
   modulo               // perform modulo operation
   mov  x0,  x7         // move modulo result into return register, X0
   // restore LR, FP, and others, then delete stake frame
   pop lr, fp
   // return to calling function
   br lr
   // end of function random_int

.data
rand_buffer:   
	.word	0x0

// end of program
