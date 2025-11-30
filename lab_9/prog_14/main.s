// Program 14: RC4 Encryption

.text
.global _start

// program start and main function
_start:
// call the write title function to print the table header
    bl writeTitle
    ldr x0, =key_buf
    bl strlength
// load references to the key buffer and s array
    ldr x0, =s_array
    ldr x1, =key_buf
// call the key scheduling algorithm function
    bl ksa
// load reference to the plain-text buffer
    ldr x2, =plain_buf
    mov x15, #0      // i = 0
    mov x9, #0      // j = 0
    mov x12, #0     // plain_buf counter
loop1:
// loop through the plain-text buffer, character by character
    ldrb w13, [x2, x12]
// call the pseudo-random generation algorithm function
    stp x0, x1, [sp, -16]!
    stp x2, x11, [sp, -16]!
    mov x1, x15
    mov x2, x9
    bl prga
    mov x15, x1
    mov x9, x2
    mov x10, x0
    ldp x2, x11, [sp], 16
    ldp x0, x1, [sp], 16
// encrypt, EX-OR, the plain-text character with key stream byte
    eor w14, w13, w10
// call the write data function to print a row of encryption
    stp x0, x1, [sp, -16]!
    stp x2, x3, [sp, -16]!
    ldr x3, =cipher_buf
    ldrb w0, [x3, x12]
    ldrb w1, [x2, x12]
    mov w2, w14
    bl writeData
    add x12, x12, #1
    ldp x2, x3, [sp], 16
    ldp x0, x1, [sp], 16
// test for null character in plain text string, and end loop
    cmp w13, #0
    b.ne loop1
end_loop1:

// exit back to the OS
    mov x8, #93
    mov x0, #0
    svc 0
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
   // exchange a[i] and a[j]
   add x1, x0, x1	 // X1 = address of a[i]
   ldrb w3, [x1]         // W3 = a[i]
   add x2, x0, x2	 // X2 = address of a[j]
   ldrb w4, [x2]         // W4 = a[j]
   strb w4, [x1]         // a[i] = W4
   strb w3, [x2]         // a[j] = W3
   // return to calling function
   br lr

// end of function swap

//-----------------------------------------------------------------------------
.global strlength
.text
strlength:
      // find the length of string
      stp lr, fp, [sp, -16]!         //push link register and frame pointer onto the stack
      mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
1:
      // start of length counting loop
      ldrb w2, [x0], #1              // load the string character at the working address
      cmp w2, #0                     // compare the character with the null char, #0
      b.eq 2f                        // branch if equal to label 2:
      add w11, w11, #1               // increment the working address
      b 1b                           // go back to beginning of loop
2:
      // compute the length of string
      ldp lr, fp, [sp], 16
      br lr
//-----------------------------------------------------------------------------

// macro for modulo operator
//   w7 = w4 % w5
// inputs:  w4 = dividend, w5 = divisor
// outputs: w6 = quotient, w7 = remainder
.macro  modulo
    udiv    w6, w4, w5          // w6 = w4 / w5
    msub    w7, w6, w5, w4      // w7 = w4 - w6 * w5
.endm

//-----------------------------------------------------------------------------

// ----------------------------------------------------------------
// key scheduling algorithm (KSA) function
//   description: initialize the s array and permutate the contents
//                of the s array according to the key values
//   inputs:  x0 - starting address of s array
//            x1 - starting address of the key string buffer
//            w11 - size of the key string (key-length) in bytes

ksa:
  stp lr, fp, [sp, -16]!         // push link register and frame pointer onto the stack
  mov fp, sp                     // copy the address of the stack pointer into the frame pointer register
  mov w2, #0                     // assign counter = 0
loop2:
  // initialize the 256 elements of the s array
  cmp w2, #256                   // check for exit condition
  b.eq end_loop2
  uxtw x4, w2
  strb w2, [x0, x4]              // assign S[i] = i
  add w2, w2, #1                 // increment counter
  bl loop2
end_loop2:
  mov w2, #0                     // i = 0
  mov w3, #0                     // j = 0
loop3:
// 256 permutations of the s array
  cmp w2, #256                   // check for exit condition
  b.eq end_loop3
  uxtw x4, w2
  ldrb w8, [x0, x4]              // W8 = S[i]
  add w3, w3, w8                 // j = j + S[i]
  mov w4, w2                     // w4 - dividend i
  mov w5, w11                    // w5 = divisor keylength
  modulo                         // call i mod keylength
  uxtw x4, w7
  ldrb w8, [x1, x4]              // W8 = Key[i mod keylength]
  add w3, w3, w8                 // j = j + S[i] + key[i mod keylength]
  mov w4, w3                     // w4 - dividend j + S[i] + key[i mod keylength]
  mov w5, #256                   // w5 = divisor 256
  modulo                         // call (j + S[i] + key[i mod keylength]) mod 256
  mov w3, w7                     // j = (j + S[i] + key[i mod keylength]) mod 256
  stp x0, x1, [sp, -16]!         // preserve registers
  stp w2, w3, [sp, -16]!
  uxtw x1, w2                    // prepare arguments for function call
  uxtw x2, w3
  bl swap
  ldp w2, w3, [sp], 16
  ldp x0, x1, [sp], 16
  add w2, w2, #1
  bl loop3
end_loop3:
  ldp lr, fp, [sp], 16           // restore registers
  br lr                          // branch back
// end function and return

// ----------------------------------------------------------------
// pseudo-random generation algorithm (PRGA) function
//   description: perform one iteration of the s array permutation,
//                and return one key-stream byte
//   input:  x0 - starting address of s array
//           x1 - current value of i
//           x2 - current value of j
//   output: x0 - key-stream byte k
//           x1 - updated value of i
//           x2 - updated value of j

prga:
  stp lr, fp, [sp, -16]!         // push link register and frame pointer onto the stack
  mov fp, sp                     // copy the address of the stack pointer into the frame pointer register
// update value of i and j
  add x1, x1, #1                 // i = i + 1
  ldrb w3, [x0, x1]              // S[i]
  uxtw x3, w3
  mov x4, x1
  mov x5, #256
  modulo                         // i mod 256
  mov x1, x7
  add x2, x2, x3                 // j = j + S[i]
  mov x4, x2
  mov x5, #256
  modulo                         // (j + S[i]) mod 256
  mov x2, x7
// swap values in s array
  stp x1, x2, [sp, -16]!
  bl swap                        // swap S[i] and S[j]
  ldp x1, x2, [sp], 16
// compute the t index
  ldrb w3, [x0, x1]              // S[i]
  ldrb w4, [x0, x2]              // S[j]
  add w4, w4, w3                 // S[i] + S[j]
  uxtw x4, w4
  mov x5, #256
  modulo                         // (S[i] + S[j]) mod 256
// read k, the t index of the s array
  mov x3, x7                     // t = (S[i] + S[j]) mod 256
  ldrb w0, [x0, x3]              // S[t]
  ldr x4, =cipher_buf
  strb w0, [x4, x12]              // store the byte into cipher buffer string
  ldp lr, fp, [sp], 16           // restore registers
  br lr                          // branch back
// end function and return

// ----------------------------------------------------------------
// write title function
//   description: print to the standard output a text line with
//                the labels for key stream, plain text, and cipher
//                text

writeTitle:
    stp lr, fp, [sp, -16]!         // push link register and frame pointer onto the stack
    mov fp, sp                     // copy the address of the stack pointer into the frame pointer register
    ldr x0, =table_header          // load argument
    bl nullwrite                   // call nullwrite(table_header)
    ldp lr, fp, [sp], 16           // restore registers
    br lr                          // branch back
// end function and return

// ----------------------------------------------------------------
// write data function
// description: print to the standard output a text line with
// values of key-stream, plain-text, and cipher-text
//
//                the key-stream and cipher-text values should be two digit hexadecimal value
//
//   input:  w0 - key-stream byte
//           w1 - plain-text character
//           w2   cipher-text byte

writeData:
    stp lr, fp, [sp, -16]!         // push link register and frame pointer onto the stack
    mov fp, sp                     // copy the address of the stack pointer into the frame pointer register
// convert key-stream byte to hexadecimal
    ldr x5, =out_buf
    ldr x6, =hex_array
// convert the upper 4-bit nibble into ascii character
    and w3, w0, #0x0F
// convert the lower 4-bit nibble into ascii character
    and w4, w0, #0xF0
    lsr w4, w4, #4
    uxtw x3, w3
    uxtw x4, w4
    ldrb w3, [x6, x3]
    ldrb w4, [x6, x4]
    strb w4, [x5, #4]
    strb w3, [x5, #5]
// place plain-text character into out_buf
    cmp w1, #0
// it allows to print the last row with null character fully
// because my write function stops at null character
    b.ne noSpace_insert
    mov w1, #32
noSpace_insert:
    strb w1, [x5, #17]
// convert cipher-text byte to hexadecimal
// convert the upper 4-bit nibble into ascii character
    and w3, w2, #0x0F
//   convert the lower 4-bit nibble into ascii character
    and w4, w2, #0xF0
    lsr w4, w4, #4
    uxtw x3, w3
    uxtw x4, w4
    ldrb w3, [x6, x3]
    ldrb w4, [x6, x4]
    strb w4, [x5, #30]
    strb w3, [x5, #31]
// call system write to print out_buf to standard output
    ldr x0, =out_buf
    bl nullwrite
// end function and return
    ldp lr, fp, [sp], 16           // restore registers
    br lr                          // branch back
// ----------------------------------------------------------------
// s[256] array data
// hex values array
.data
s_array:    .space 256
hex_array:  .byte 0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66
// ----------------------------------------------------------------
// buffers for holding the key string, plain-text string,
// cipher-test string and table header

key_buf:      .asciz     "cs1337"
plain_buf:    .asciz     "extra_credit"
cipher_buf:   .asciz    "                                                                   "
table_header: .asciz    "Key Stream   Plain Text   Cipher Text\n"

// ----------------------------------------------------------------
// buffer for write system call

out_buf:     .ascii     "                                                                   \n"


// end of program
