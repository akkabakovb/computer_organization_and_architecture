// coin toss program, written in assembly
// different coding approach than the coin.c program
.text
.global _start

_start:
    // begin for-type loop control: loop 5-times
    mov   x19, #5           // preload count-down counter with 5

loop_top:
    // call coin_flip function
    bl    coin_flip          // branch w/ return address saved in link register

    // loop control
    sub   x19, x19,  #1      // decrement the loop counter by one
    cbnz  x19, loop_top      // compare counter and jump back to top if not zero

exit:
    // return to the operating system
    mov   x8,  #93           // system call number for exit
    mov   x0,  #0            // set return code = 0
    svc   #0                 // call the kernel

coin_flip:
    // coin flip function

    // generate random number and store results in 'buffer'
    mov   x8,  #278          // system call number for get random number
    ldr   x0,  =buffer       // set address to the start of buffer memory
    mov   x1,  #4            // set buffer size to 4 bytes
    mov   x2,  #0            // set flags to 0
    svc   #0                 // call the kernel

    // set the address for the output string
    ldr   x1, =str_heads     // preload string address for 'heads'
    ldr   x0, =buffer        // set address to the start of buffer memory
    ldrb  w2,  [x0]          // read first byte (random number) from buffer
    and   w2,  w2,  #1       // mask off all bits other than bit 0
    cbnz  x2,  write         // compare bit and branch if 1 to write
    ldr   x1, =str_tails     // replace string address with 'tails'

write:
    // print string to the terminal
    mov   x8,  #64           // system call number for write
    mov   x0,  #1            // set to file #1, standard output
    mov   x2,  #6            // write six characters
    svc   #0                 // call the kernel

_coil_flip_return:
    // return to calling function
    br    lr                 // branch using the address in link register

.data

str_heads:
        .asciz "heads\n"
str_tails:
        .asciz "tails\n"
buffer:
        .octa  0x0, 0x0, 0x0, 0x0
