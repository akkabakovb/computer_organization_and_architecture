// Program 2:  Printing to the terminal screen
// 
// A program that prints an array of characters to the standard output
//                                            (terminal monitor)

.global _start
.text
_start:
    // code for writing message to stdout
mov x8, #64                 // set register x8 with syscall number for write command
mov x0, #0                  // set register x0 with the file descriptor number
ldr x1, =hello_string       // set register x1 with the address of the string
mov x2, #13                 // set register x2 with the string length
svc 0                       // make supervisory call to the kernel

  // assembly code for exiting the program
mov x8, #93                // set register x8 with syscall number for exit command
mov x0, #0                 // set register x0 with return value (=0 for no errors)
svc 1                      // make a supervisory call to the linux kernel

.data
hello_string:  .ascii  "Hello World!\n"

// end of program
