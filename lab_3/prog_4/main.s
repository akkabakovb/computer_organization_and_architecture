// Program 4:  Memory buffer copy
//
// Read data from one area of memory and copy it to another area of memory
//   then print the copied memory contents to the standard output

// register usage (pick the registers and fill in the values)
//   reg  x0  = address of the input buffer
//   reg  x1  = address of the output buffer
//   reg  w2  = working register for temporarily holding a byte of data

.text
.global _start

_start:
    // Set up memory copy task
    ldr x0, =input_str                  // load the address of the input string
    ldr x1, =output_str                 // load the address of the output string

    // Copy one byte at a time, repeat n times
    ldr w2, [x0, #0]                  // load the first character into working register
    strb w2, [x1, #0]                 // store the first character into memory
    ldr w2, [x0, #1]                  // load the second character into working register
    strb w2, [x1, #1]                 // store the second character into memory and so on ...
    ldr w2, [x0, #2]
    strb w2, [x1, #2]
    ldr w2, [x0, #3]
    strb w2, [x1, #3]
    ldr w2, [x0, #4]
    strb w2, [x1, #4]
    ldr w2, [x0, #5]
    strb w2, [x1, #5]
    ldr w2, [x0, #6]
    strb w2, [x1, #6]
    ldr w2, [x0, #7]
    strb w2, [x1, #7]
    ldr w2, [x0, #8]
    strb w2, [x1, #8]
    ldr w2, [x0, #9]
    strb w2, [x1, #9]
    ldr w2, [x0, #10]
    strb w2, [x1, #10]
    ldr w2, [x0, #11]
    strb w2, [x1, #11]
    ldr w2, [x0, #12]
    strb w2, [x1, #12]
                      // repeat n-1 more times

    // append a new line character to the end of the output string
    mov w2, #10                // set working register with the new line value (= #'\n')
    strb w2, [x1, #13]         // store character into memory

    // writing output string to stdout
    mov x8, #64                // set register with syscall number for write command
    mov x0, #0                 // set register with the file descriptor number
    ldr x1, =output_str        // set register with the address of the string
    mov x2, #14                // set register with the string length
    svc 0                      // make supervisory call to the OS

    // exiting the program
    mov x8, #93                // set register with syscall number for exit command
    mov x0, #0                 // set register with return value (=0 for no errors)
    svc 0                      // make supervisory call to the OS

.data
// define the input or source string
input_str:    .ascii   "BENGAL TIGERS"

// define the output or destination string space
output_str:   .fill    14, 1, 0

// end of program
