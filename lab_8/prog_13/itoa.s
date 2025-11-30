
.global itoa
.text
  itoa:
  stp lr, fp, [sp, -16]!             //push link register and frame pointer onto the stack
  mov fp, sp              // copy the address of the stack pointer into the frame pointer register
  uxtw x2, w1             // make working copy of address
  mov w3, #10             // set exponent = 10
  cbz w0, handle_zero                // check whether integer equal to 0 or not
  stp w0, w1, [sp, -16]!             // reserve registers
  stp x2, xzr, [sp, -16]!
  mov w0, w3              // set argument desired exponent
  bl pow                  // calculate 10^(w)
  mov w4, w0              // move the result of function
  ldp x2, xzr, [sp], 16             //restore contents of registers
  ldp w0, w1, [sp], 16
  mov w5, w4              // compare variable p = 10^(w)
  mov w6, #0              // create counter c=0

// find first power of ten to use (remember to go left to right)
findstart:

  cmp w5, w0          // compare p and n
  b.le finddigit      // if p<=n branch to finddigit
  sub w3, w3, #1      // otherwise decrement exponent
  stp w0, w1, [sp, -16]!         // move on stack caller-saved register that being used in macro code
  stp x2, xzr, [sp, -16]!        // move on stack caller-saved register that being used in macro code
  mov w0, w3          // set argument desired exponent
  bl pow
  mov w5, w0          // move the result of function
  mov w7, w5          // working copy of 10^(w)
  ldp x2, xzr, [sp], 16         // restore contents of registers
  ldp w0, w1, [sp], 16          // restore contents of registers
  b findstart

// determine the digit associated for the given power of ten
finddigit:
  subs w8, w0, w5     // calculate the difference between n and p
  cmp w8, w7          // is the difference greater than 10^(w)
  b.lt substract      // if dif<=p branch to substract
  add w6, w6, #1      // increment counter
  add w5, w5, w7      // add to compare value p : 10^(w)
  b finddigit
//
nextdigit:
  sub w3, w3, #1      // decrement ewponent
  stp w0, w1, [sp, -16]!         // move on stack caller-saved register that being used in macro code
  stp x2, xzr, [sp, -16]!        // move on stack caller-saved register that being used in macro code
  mov w0, w3          // set argument desired ewponent
  bl pow
  mov w5, w0          // move the result of function
  mov w7, w5          // working copy of 10^(w)
  ldp x2, xzr, [sp], 16         // restore contents of registers
  ldp w0, w1, [sp], 16          // restore contents of registers
  cmp w0, w5          // compare new 10^(w) with n
  b.ge finddigit      // if n>=10^(w) determine the leftmost digit of n
  b write             // otherwise write character '0'

// if successfully identified digit,
//     subtract this left most digit from remaining number
substract:
  add w6, w6, #1      // increment counter
  mul w9, w6, w7      // multiply counter by factor of 10^(w)
  sub w0, w0, w9      // substract leftmost digit

// write ASCII character to newt character space in string buffer
write:
// convert digit to ASCII
  add w6, w6, #48     //calculate ascii value for leftmost digit
  strb w6, [x2], #1    //write character into output buffer string
  mov w6, #0          //reassign counter

// compare exponential to zero and loop back for newt digit if not zero
  cmp w3, #0          //if exponent is not zero
  b.ne nextdigit      //branch to newt digit

// add newline character and null character to the end of the string
  //mov w6, #10
  //str w6, [w2], #1
  //mov w6, #0
  //str w6, [w2]

finish:
//restore the stack
  ldp lr, fp, [sp], 16          //push link register and frame pointer onto the stack
  br lr
handle_zero:
  mov w6, #48                   //store zero character into the string buffer
  strb w6, [x2], #1
  bl finish                     
