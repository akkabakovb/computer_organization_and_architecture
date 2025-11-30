//  macro nullwrite
//    write a null-terminated character string to stdout
//
//  macro parameter
//    outstr    label representing the memory address of output string
//
//  register usage
//    reg   x0    output str address
//    reg   x1    search address
//    reg   w2    tmp search bit
//    reg   x3    str length
//
//  labels
//    1:        Length loop
//    2:        Output syscall

.macro nullwrite outstr

    // find the length of string
    mov x0, \outstr                // load the address for outstr
    mov x1, x0                     // make a working copy of the address
1:
    // start of length counting loop
    ldrb w2, [x1]                  // load the string character at the working address
    cmp w2, #0                     // compare the chararcter with the null char, #0
    b.eq 2f                        // branch if equal to label 2:
    add x1, x1, #1                 // increment the working address
    b 1b                           // go back to beginning of loop
2:
    // compute the length of string
    sub x3, x1, x0                 // calculate string length,
                                   //     length = end addr - start addr

    // Setup write syscall
    mov x8, #64                    // set up 'write' operation
    mov x0, #0                     // set up 'stdout' file number
    mov x1, \outstr                // set up string's starting address
    mov x2, x3                     // set up string's length
    svc 0                          // call the linux kernel

.endm                              // end macro code

// end of file
