// Program 3:  Text buffer and memory storage
//
// comment on what your code will do
//  the program loads registers with ascii characters, then stores the ascii characters in string, in RAM, by address, 
//  printing out message on the screen and exits the program
// register usage:
//   reg  x8  = syscall number for write and later exit commands   
//   reg  x1  = address of the output buffer
//   reg  x2  = text length value
//   reg  x0  = file descriptor number and later return value 
//   reg  x11 = starting memory address of the output buffer
//   reg w0-w10  = ASCII values from the message

.text
.global _start

_start:
    // place immediate values of ASCII characters into registers
    mov w0, #73    // Load ASCII value of 'I' (73) into w0
    mov w1, #83    // Load ASCII value of 'S' (83) into w1
    mov w2, #85    // Load ASCII value of 'U' (85) into w2
    mov w3, #32    // Load ASCII value of ' ' (space, 32) into w3
    mov w4, #67    // Load ASCII value of 'C' (67) into w4
    mov w5, #83    // Load ASCII value of 'S' (83) into w5
    mov w6, #32    // Load ASCII value of ' ' (space, 32) into w6
    mov w7, #50    // Load ASCII value of '2' (50) into w7
    mov w8, #48    // Load ASCII value of '0' (48) into w8
    mov w9, #50    // Load ASCII value of '2' (50) into w9
    mov w10, #52   // Load ASCII value of '4' (52) into w10


    // store character bytes into the output buffer memory
       ldr x11, =outputbuf             // load the starting memory address of the output buffer
       strb w0, [x11, #0]              // store the first character into output buffer
       strb w1, [x11, #1]              // store the second character into output buffer
       strb w2, [x11, #2]              // store the third character into the output buffer and so on...
       strb w3, [x11, #3]              // the immediate value represents the offset in bytes 
       strb w4, [x11, #4]
       strb w5, [x11, #5]
       strb w6, [x11, #6]
       strb w7, [x11, #7]
       strb w8, [x11, #8]
       strb w9, [x11, #9]
       strb w10, [x11, #10]
    // code for writing message to stdout
  mov x8, #64             // set register with syscall number for write command
  mov x0, #0              // set register with the file descriptor number
  ldr x1, =outputbuf      // set register with the address of the output buffer
  mov x2, #12             // set register with the text length
  svc 0                   // make supervisory call to the OS
    // code for exiting the program
  mov x8, #93             // set register with syscall number for exit command
  mov x0, #0              // set register x0 with return value (=0 for no errors)
  svc 0                   // make supervisory call to the OS

.data
// define memory space for the output buffer
outputbuf:  .ascii  "           \n"

// end of program
