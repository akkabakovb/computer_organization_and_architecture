.global nullwrite
.text
nullwrite:
      // find the length of string
      stp lr, fp, [sp, -16]!                    //push link register and frame pointer onto the stack
      mov fp, sp                     //copy the address of the stack pointer into the frame pointer register
      mov x4, x0                     //make working copy of output string address
1:
      // start of length counting loop
      ldrb w2, [x0]                  // load the string character at the working address
      cmp w2, #0                     // compare the chararcter with the null char, #0
      b.eq 2f                        // branch if equal to label 2:
      add x0, x0, #1                 // increment the working address
      b 1b                           // go back to beginning of loop
2:
      // compute the length of string
      sub x3, x0, x4                 // calculate string length = end addr - start addr,
      // Setup write syscall
      mov x8, #64                    // set up 'write' operation
      mov x0, #0                     // set up 'stdout' file number
      mov x1, x4                     // set up string's starting address
      mov x2, x3                     // set up string's length
      svc 0                          // call the linux kernel
      ldp lr, fp, [sp], 16
      br lr
