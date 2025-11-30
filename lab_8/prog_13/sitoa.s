// Signed integer to ASCII function
//
// description: Convert a signed integer number into an ASCII string
//

.global SITOA

SITOA:
   stp lr, fp, [sp, -16]!             //push link register and frame pointer onto the stack
   mov fp, sp              // copy the address of the stack pointer into the frame pointer register
   // test the signed integer number for negative
   cmp x0, #0
   // on positive value branch to Positive label
   b.gt Positive
   // else negate value
   mvn x0, x0
   add x0, x0, #1
   // add minus sign to character string buffer
   mov w2, #45
   strb w2, [x1, #0]
   // adjust the starting address of the buffer for UITOA function
   add x1, x1, #1
Positive:
   // call the UITOA function
   bl itoa
   // exit back to the calling function
   ldp lr, fp, [sp], 16          //push link register and frame pointer onto the stack
   br lr
// end of program
