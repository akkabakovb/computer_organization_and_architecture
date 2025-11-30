// Program 5:  Hello World Revised
//
// Read data from one area of memory and copy it to another area of memory
//   then print the copied memory contents to the standard output

// Displays "Hello World!" and exits with the error code 0.
//   Uses a macro that prints a string with a terminating null character

.include "write.s"

.text
.global _start

_start:
    // Write a null-terminating string to the standard output

    ldr x5, =string_1             // envoke the macro code contained in the file nullwrite.s
    nullwrite x5                  //      and pass the text data label "string_1" to the macro

    // exiting the program
    mov x8, #93                   // set up 'exit' command
    mov x0, #0                    // set up return value (=0 for no errors)
    svc 0                         // call  the linux kernel

.data
// define the hello string
string_1:    .asciz   "Hello World!\n"

// end of program
