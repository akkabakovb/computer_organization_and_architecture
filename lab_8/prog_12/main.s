// Program 12: Signed Numbers
//
// description: Convert a given signed integer number into an
//   ASCII string representation and write it to stdout.
//
//   Load the integer number -209867295 and writes it ASCII string.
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
// input:
.equ    basenum, -209867295

.global _start
.text

_start:
   // create a frame for main and preserve LR and FP registers on the stack
   push lr, fp                    //push link register and frame pointer onto the stack
   mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
   // load the signed integer number
   ldr x0, =basenum
   //movz x0, (basenum & 0xFFFF), LSL #0
   //movk x0, (basenum>>16) & 0xFFFF, LSL #16
   // load the address of the character string buffer
   ldr x1, =outstr
   push x0, x1                    //push variables into the stack to call function 'sitoa'
   // call the SITOA function
   bl SITOA
   pop x0, x1                     //pop variables out from the stack
   ldr x0, =outstr                //load argument for the function 'nullwrite'
   // call the nullwrite function
   bl nullwrite
   // exit back to the OS
   mov x8, #93
   mov x0, #0
   svc 0
.data
outstr:
   .fill 16
// end of program
