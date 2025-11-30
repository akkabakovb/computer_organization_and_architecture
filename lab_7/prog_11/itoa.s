
.global itoa
.text
  itoa:
  stp lr, fp, [sp, -16]!             //push link register and frame pointer onto the stack
  mov fp, sp              // copy the address of the stack pointer into the frame pointer register
  mov x2, x1              // make working copy of address
  mov x3, #10             // set exponent = 10
  stp x0, x1, [sp, -16]!             // reserve registers
  stp x2, xzr, [sp, -16]!
  mov x0, x3              // set argument desired exponent
  bl pow                  // calculate 10^(x)
  mov x4, x0              // move the result of function
  ldp x2, xzr, [sp], 16             //restore contents of registers
  ldp x0, x1, [sp], 16
  mov x5, x4              // compare variable p = 10^(x)
  mov x6, #0              // create counter c=0

// find first power of ten to use (remember to go left to right)
findstart:

  cmp x5, x0          // compare p and n
  b.le finddigit      // if p<=n branch to finddigit
  sub x3, x3, #1      // otherwise decrement exponent
  stp x0, x1, [sp, -16]!         // move on stack caller-saved register that being used in macro code
  stp x2, xzr, [sp, -16]!        // move on stack caller-saved register that being used in macro code
  mov x0, x3          // set argument desired exponent
  bl pow
  mov x5, x0          // move the result of function
  mov x7, x5          // working copy of 10^(x)
  ldp x2, xzr, [sp], 16         // restore contents of registers
  ldp x0, x1, [sp], 16          // restore contents of registers
  b findstart

// determine the digit associated for the given power of ten
finddigit:
  subs x8, x0, x5     // calculate the difference between n and p
  cmp x8, x7          // is the difference greater than 10^(x)
  b.lt substract      // if dif<=p branch to substract
  add x6, x6, #1      // increment counter
  add x5, x5, x7      // add to compare value p : 10^(x)
  b finddigit
//
nextdigit:
  sub x3, x3, #1      // decrement exponent
  stp x0, x1, [sp, -16]!         // move on stack caller-saved register that being used in macro code
  stp x2, xzr, [sp, -16]!        // move on stack caller-saved register that being used in macro code
  mov x0, x3          // set argument desired exponent
  bl pow
  mov x5, x0          // move the result of function
  mov x7, x5          // working copy of 10^(x)
  ldp x2, xzr, [sp], 16         // restore contents of registers
  ldp x0, x1, [sp], 16          // restore contents of registers
  cmp x0, x5          // compare new 10^(x) with n
  b.ge finddigit      // if n>=10^(x) determine the leftmost digit of n
  b write             // otherwise write character '0'

// if successfully identified digit,
//     subtract this left most digit from remaining number
substract:
  add x6, x6, #1      // increment counter
  mul x9, x6, x7      // multiply counter by factor of 10^(x)
  sub x0, x0, x9      // substract leftmost digit



// write ASCII character to next character space in string buffer
write:
// convert digit to ASCII
  add x6, x6, #48     //calculate ascii value for leftmost digit
  str x6, [x2], #1    //write character into output buffer string
  mov x6, #0          //reassign counter

// compare exponential to zero and loop back for next digit if not zero
  cmp x3, #0          //if exponent is not zero
  b.ne nextdigit      //branch to next digit

// add newline character and null character to the end of the string
  mov x6, #10
  str x6, [x2], #1
  mov x6, #0
  str x6, [x2]


//restore the stack
  ldp lr, fp, [sp], 16          //push link register and frame pointer onto the stack
  br lr
