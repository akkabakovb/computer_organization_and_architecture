// Program 9: ITOA
//
// description: Convert a given unsigned integer number into an
//   ASCII string representation and write it to stdout.
//
//   Load the integer number 209867295 and writes it ASCII string.

// input:
.include "write.s"
.equ    basenum, 209867295

// macro: pow
//
// description: Calculate the exponential answer for a base value raised
//   to the exponential value. Process of iterative multiplications.
//   Important examples: a^0 = 1, a^1 = a, a^2 = a * a
//
// register usage:
//   base:  x10
//   exp:   x11
//   total: x12
//
// labels used:
//   1: loop
//   2: exiting loop
//
// output register: x0
//   result: 10^(exp)
.macro      pow exp

  mov x10, #10   //load base = 10
  mov x11, \exp  //load argument = exponent
  mov x12, #1    //load the result = 1

1:
  cmp x11, #0    //is the exponent 0
  b.eq 2f
  mul x12, x12, x10 //multiply result by base: 10
  sub x11, x11, #1 //decrement exponent
  b 1b
2:
  mov x10, x12    //move the result into output register

.endm

// main program
//
// description: Identify the largest unsigned base-10 number for 32-bit word.

// register usage:
//   output address: x2 
//   working copy of the output address: x3
//   number to process: x6
//   working compare variable p: x5
//   current 10^x: x10
//   current power (x from above): x4
//   loop counter: x7

.global _start

// initialize process
_start:
  ldr x2, =outstr     // load the address of output string
  mov x3, x2          // make working copy of address
  mov x4, #10         // set exponent x
  pow x4              // calculate 10^(x)
  mov x5, x10         // compare variable p = 10^(x)
  movz x6, (basenum & 0xFFFF), LSL #0       // load given number n = 209867295 using movz to load lower 16 bits first
  movk x6, (basenum>>16) & 0xFFFF, LSL #16  // and movk to load upper 16 bits because value of basenum too large for mov
  mov x7, #0          // create counter c=0

// find first power of ten to use (remember to go left to right)
findstart:
  cmp x5, x6          //compare p and n
  b.le finddigit      //if p<=n branch to finddigit
  sub x4, x4, #1      //otherwise decrement exponent
  pow x4              //calculate new compare value
  mov x5, x10          //set p equal new compare variable
  b findstart

// determine the digit associated for the given power of ten
finddigit:
  subs x8, x6, x5     //calculate the difference between n and p
  cmp x8, x10          //is the difference greater than 10^(x)
  b.lt substract      //if dif<=p branch to substract
  add x7, x7, #1      //increment counter
  add x5, x5, x10     //add to compare value p 10^(x)
  b finddigit
//
nextdigit:
  sub x4, x4, #1      //decrement exponent
  pow x4              //this part of code filters out any leading zeros
  mov x5, x10
  cmp x6, x10         //compare new 10^(x) with n
  b.ge finddigit      //if n>=10^(x) determine the leftmost digit of n
  b write             //otherwise write character '0'

// if successfully identified digit,
//     subtract this left most digit from remaining number
substract:
  add x7, x7, #1      //increment counter
  mul x9, x7, x10      //multiply counter by factor of 10^(x)
  sub x6, x6, x9      //substract leftmost digit



// write ASCII character to next character space in string buffer
write:
// convert digit to ASCII
  add x7, x7, #48     //calculate ascii value for leftmost digit
  str x7, [x3], #1    //write character into output buffer string
  mov x7, #0          //reassign counter

// compare exponential to zero and loop back for next digit if not zero
  cmp x4, #0          //if exponent is not zero
  b.ne nextdigit      //branch to next digit

// add newline character and null character to the end of the string
  mov x7, #10
  str x7, [x3], #1
  mov x7, #0
  str x7, [x3]

// print string to stdout
  ldr x13, =outstr
  nullwrite x13

// exit back to kernel
exit:
  mov x8, #93      //set up "exit" command
  mov x0, #0       //set up return value 0
  svc 0            //call the linux cernel

.data
outstr:     .fill 'y+2'        // the max output size is 'y' digits characters
                               //   plus terminating characters

// end of program
