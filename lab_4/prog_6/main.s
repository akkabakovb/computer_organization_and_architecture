// Program 6:  Duplicate Filter
//
// Write a program that takes a string and removes the duplicate letters.
//
//  register usage
//    reg   x0    instr str address
//    reg   x1    search address
//    reg   x2    outstr str address
//    reg   x3    insert address
//    reg   w4    tmp search bit
//    reg   w5    tmp search bit for the next character in the string
//    reg   x8    write system call

//  labels
//    1:        compare loop
//    2:        writing string to stdout and exit syscall

.include "write.s"

.global _start

_start:
   // Your code here
ldr x0, =instr      // load the address for instr
mov x1, x0          // make a working copy of the address
ldr x2, =outstr     // load the address for outstr
mov x3, x2          // make a working copy of the address
1:
ldrb w4, [x1], #1       // load the string character at the working address
cmp w4, #0          // compare character with the null char
b.eq 2f             // if equal branch to label 2
ldrb w5, [x1]       // load the string character at the next working address
cmp w4, w5          // compare character with the next character in the string
b.eq 1b             // if characters are equal branch to label 1
strb w4, [x3], #1   // store the character into outstr
b 1b
2:
// Write a null-terminating string to the standard output
mov w4, #0          // load null character into w4 register
strb w4, [x3]       // store null character into outstr
ldr x6, =outstr     // envoke the macro code contained in the file write.s
nullwrite x6        // and pass the text data label "string_1" to the macro

// exiting the program
mov x8, #93                   // set up 'exit' command
mov x0, #0                    // set up return value (=0 for no errors)
svc 0                         // call  the linux kernel

.data
instr:      .asciz      "I jjust  waant thhis sttuppidd tthingg too wworrkk!!\n"
outstr:     .fill       128, 1, 0     // Reserve 128 bytes

// end of program
