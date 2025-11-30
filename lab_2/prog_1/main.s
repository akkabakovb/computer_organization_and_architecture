// Program 1
//
// A simple program that exits the program back to the operating system

.global  _start

_start:
  // assembly code for exiting the program
mov x8, #93                 // set register x8 with syscall number for exit command
mov x0, #0                  // set register x0 with return value (=0 for no errors)
svc 0                      // make a supervisory call to the linux kernel

// end of program
