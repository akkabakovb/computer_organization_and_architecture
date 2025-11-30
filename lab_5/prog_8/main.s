// Program 8: Cloning DNA Sequences
//
// Tool for the biology lab, which clones DNA sequences
// Aim is to mitigate replication errors by showing the expected pairs so
// that biologists can double check the complementary sequences
//
// In DNA strings, symbols “A” and “T” are complements of each other,
// as are “C” and “G”
// Registers usage
// x0 - address instr
// x1 - working copy of address instr
// x2 - address buffer
// x3 - working copy of address buffer
// w4 - temporary search byte
// w5 - temporary working byte
// x6 - argument for the macro nullwrite
// x8 - 'exit' system call
.include "write.s"

.global _start

_start:
 ldr x0, =instr    //load the starting address of instr
 mov x1, x0        //make a working copy of address instr
 ldr x2, =buffer   //load the starting address of buffer
 mov x3, x2        //make a working copy of address buffer

loop:

 ldrb w4, [x1], #1  //load the character into search register
 cmp w4, #0        //compare with null character
 b.eq done         //if equal branch to label done
 cmp w4, #71       //compare with 'G' character
 b.eq 1f           //if equal branch to label 1
 cmp w4, #65        //compare with 'A' character
 b.eq 2f
 cmp w4, #67       //compare with 'C' character
 b.eq 3f
 cmp w4, #84       //compare with 'T' character
 b.eq 4f

loop_bottom:
  strb w5, [x3], #1
  b loop
1:
 mov w5, #67       //load complement of 'G' - 'C' into the register
 bl loop_bottom
2:
 mov w5, #84       //load complement of 'A' - 'T' into the register
 bl loop_bottom
3:
 mov w5, #71       //load complement of 'C' - 'G' into the register
 bl loop_bottom
4:
 mov w5, #65       //load complement of 'T' - 'A' into the register
 bl loop_bottom

done:
// Write a null-terminating string to the standard output
 mov w4, #10         // load new line character into w4 register
 strb w4, [x3], #1   // store new line character into buffer
 mov w4, #0          // load null character into w4 register
 strb w4, [x3]       // store null character into buffer
 ldr x6, =buffer     // envoke the macro code contained in the file write.s
 nullwrite x6        // and pass the text data label "buffer" to the macro

//exiting program
 mov x8, #93      //set up "exit" command
 mov x0, #0       //set up return value 0
 svc 0            //call the linux cernel


.data
instr:      .ascii      "GTATCGATCGATCGATCGATTATATTTTCGACGAGATTTAAATATATATA"
            .asciz      "TATACGAGAGAATACAGATAGACAGATTA"
buffer:     .fill       81, 1, 0
// end of program
