// Program 13: Card Game 25
//
//-----------------------------------------------------------------------------

// Macros for common stack operations
//
// Examples: using push and pop to preserve the link register and frame pointer
//   push  lr  fp
//   pop   lr  fp

// push operand
.macro      push    xn0,    xn1
    stp     \xn0,   \xn1,   [sp, -16]!
.endm

// pop operand
.macro      pop     xn0,    xn1
    ldp     \xn0,   \xn1,   [sp], 16
.endm

//-----------------------------------------------------------------------------
.global _start

_start:
    // define a byte array of 52 playing cards
    ldr x0, =deck       // starting address of an array
    mov x1, #52         // the length of an array
    mov x2, #13         // number of cards in each suit
    mov x3, #0          // i = 0 preassign for-loop
    mov x4, #1          // counter of suits
    // Starting from red diamonds
    mov x5, #0x01       // the value of the diamond ace (negative)
suit:
    cmp x3, x2
    b.ge switch
    str x5, [x0, x3]    // store the card onto the deck
    add x5, x5, #1      // increment the value of the card to next
    add x3, x3, #1      // increment i
    bl suit
switch:
    cmp x4, #1
    b.ne clubs
    mov x5, #0x21       // the value of the hearts ace (negative)
    add x0, x0, x3      // update the offset of the array
    mov x3, #0          // update i=0
    add x4, x4, #1      // update counter of suits
    bl suit
clubs:
    cmp x4, #2
    b.ne spades
    mov x5, #0x31       // the value of the club ace (positive)
    add x0, x0, x3      // update the offset of the array
    mov x3, #0          // update i=0
    add x4, x4, #1      // update counter of suits
    bl suit
spades:
    cmp x4, #3
    b.ne exit
    mov x5, #0x11       // the value of the spades ace (positive)
    add x0, x0, x3      // update the offset of the array
    mov x3, #0          // update i=0
    add x4, x4, #1      // update counter of suits
    bl suit
exit:
    ldr x0, =deck       // load the start address of the deck array
    // shuffle the cards by calling the Fisher-Yates algorithm
    push x0, x1         // preserve registers
    bl shuffle          // call the shuffle(deck[])
    pop x0, x1          // restore registers
    // deal the cards to the four players into piles of 13 cards
    mov x2, #13         // assign X2 the maximum number of cards in pile
    // load starting addresses each player's pile
    ldr x3, =first_pile
    ldr x4, =second_pile
    ldr x5, =third_pile
    ldr x6, =fourth_pile
    // preserve those addresses on the stack
    push x3, x4
    push x5, x6
    mov x7, x0
deal_cards:
    // populate players piles seqentially
    cmp x2, #0
    b.eq deal_exit
    ldrb w8, [x7], #1
    ldrb w9, [x7], #1
    ldrb w10, [x7], #1
    ldrb w11, [x7], #1
    strb w8, [x3], #1
    strb w9, [x4], #1
    strb w10, [x5], #1
    strb w11, [x6], #1
    sub x2, x2, #1
    bl deal_cards
deal_exit:
    pop x5, x6      // restore addresses
    pop x3, x4
    mov x7, #0      // reset sum to zero
    mov x2, #0 			// counter of the rounds
game_out_loop:
    add x2, x2, #1  // increment counter of the rounds
    // start the outter loop of going through the 13 rounds of cards
    cmp x2, #13
    b.gt no_winner
    mov w12, #1			// counter of the players
game_in_loop:
    cmp x7, #25     // check for the winning case
    b.eq winner
    cmp w12, #4     // check whether round is finished or not
    b.gt game_out_loop
    // next sequence of if-else statements aims to delt the card from appropriate pile according to players number
    cmp w12, #1
    b.ne second
    ldrb w13, [x3], #1
    b decode
second:
    cmp w12, #2
    b.ne third
    ldrb w13, [x4], #1
    b decode
third:
    cmp w12, #3
    b.ne fourth
    ldrb w13, [x5], #1
    b decode
fourth:
    ldrb w13, [x6], #1
decode:
    uxtw x13, w13
    and x14, x13, #0x30		     // decode the suit
    and x15, x13, #0x0f		     // decode the value
    add w16, w12, #48		       // make the player's number char
    cmp w14, #0x00		         // check the suit
    b.ne spade_d
    ldr x17, =diamond_string	 // load the output string for Diamond card
    add x17, x17, #7		       // update the offset
    strb w16, [x17], #3		     // substitute char in the string with player's number
    add x7, x15, x7		         // calculate sum
    mov x18, x7			           // preserve the sum
    push x0, x1			           // push values onto the stack
    push x2, x3
    push x4, x5
    push x6, x7
    push x8, x9
    mov x0, x15         			// prepare the arguments
    mov x1, x17
    bl itoa			              // call itoa(card's value)
    mov x0, x15               // set arguments
    add x17, x17, #12
    mov x1, x17
    bl itoa                   // call itoa(card's values) for the second appearance in the output string
    mov x0, x18
    add x17, x17, #6
    mov x1, x17
    bl SITOA                  // call sitoa(sum)
    ldr x0, =diamond_string
    bl nullwrite              // print the output string with the neccessary information
    mov w16, #32
    strb w16, [x17, #2]       // 'clear' values in the string
    strb w16, [x17, #1]
    strb w16, [x17]
    strb w16, [x17, #-1]
    strb w16, [x17, #-5]
    strb w16, [x17, #-6]
    strb w16, [x17, #-17]
    strb w16, [x17, #-18]
    pop x8, x9                // restore working values
    pop x6, x7
    pop x4, x5
    pop x2, x3
    pop x0, x1
    add x12, x12, #1          // increment players number value
    bl game_in_loop           // branch back to inner loop
spade_d:
    cmp w14, #0x10
    b.ne heart_d
    ldr x17, =spade_string
    add x17, x17, #7		      // update the offset
    strb w16, [x17], #3		    // substitute char in the string with player's number
    sub x7, x7, x15		        // calculate sum
    mov x18, x7			          // preserve the sum
    push x0, x1			          // push values onto the stack
    push x2, x3
    push x4, x5
    push x6, x7
    push x8, x9
    mov x0, x15			          // prepare the arguments
    mov x1, x17
    bl itoa		               	// call itoa(card's value)
    mov x0, x15
    add x17, x17, #9
    mov x1, x17
    bl itoa
    mov x0, x18
    add x17, x17, #6
    mov x1, x17
    bl SITOA
    ldr x0, =spade_string
    bl nullwrite
    mov w16, #32
    strb w16, [x17, #2]
    strb w16, [x17, #1]
    strb w16, [x17]
    strb w16, [x17, #-1]
    strb w16, [x17, #-5]
    strb w16, [x17, #-6]
    strb w16, [x17, #-14]
    strb w16, [x17, #-15]
    pop x8, x9
    pop x6, x7
    pop x4, x5
    pop x2, x3
    pop x0, x1
    add x12, x12, #1
    bl game_in_loop
heart_d:
    cmp w14, #0x20
    b.ne club_d
    ldr x17, =heart_string
    add x17, x17, #7		    // update the offset
    strb w16, [x17], #3	  	// substitute char in the string with player's number
    sub x7, x7, x15	      	// calculate sum
    mov x18, x7			        // preserve the sum
    push x0, x1		         	// push values onto the stack
    push x2, x3
    push x4, x5
    push x6, x7
    push x8, x9
    mov x0, x15		         	// prepare the arguments
    mov x1, x17
    bl itoa			            // call itoa(card's value)
    mov x0, x15
    add x17, x17, #10
    mov x1, x17
    bl itoa
    mov x0, x18
    add x17, x17, #6
    mov x1, x17
    bl SITOA
    ldr x0, =heart_string
    bl nullwrite
    mov w16, #32
    strb w16, [x17, #2]
    strb w16, [x17, #1]
    strb w16, [x17]
    strb w16, [x17, #-1]
    strb w16, [x17, #-5]
    strb w16, [x17, #-6]
    strb w16, [x17, #-15]
    strb w16, [x17, #-16]
    pop x8, x9
    pop x6, x7
    pop x4, x5
    pop x2, x3
    pop x0, x1
    add x12, x12, #1
    bl game_in_loop
club_d:
    ldr x17, =club_string
    add x17, x17, #7		  // update the offset
    strb w16, [x17], #3		// substitute char in the string with player's number
    add x7, x15, x7		    // calculate sum
    mov x18, x7			      // preserve the sum
    push x0, x1			      // push values onto the stack
    push x2, x3
    push x4, x5
    push x6, x7
    push x8, x9
    mov x0, x15			      // prepare the arguments
    mov x1, x17
    bl itoa			          // call itoa(card's value)
    mov x0, x15
    add x17, x17, #8
    mov x1, x17
    bl itoa
    mov x0, x18
    add x17, x17, #6
    mov x1, x17
    bl SITOA
    ldr x0, =club_string
    bl nullwrite
    mov w16, #32
    strb w16, [x17, #2]
    strb w16, [x17, #1]
    strb w16, [x17]
    strb w16, [x17, #-1]
    strb w16, [x17, #-5]
    strb w16, [x17, #-6]
    strb w16, [x17, #-13]
    strb w16, [x17, #-14]
    pop x8, x9
    pop x6, x7
    pop x4, x5
    pop x2, x3
    pop x0, x1
    add x12, x12, #1
    bl game_in_loop
no_winner:
    // print to the terminal that no player won, then exit program
    ldr x0, =draw_string
    bl nullwrite
    // exit the program
    // exit back to the OS
    mov x8, #93
    mov x0, #0
    svc 0
winner:
    // print to the terminal that the i-th player won the Game
    add w16, w12, #47		// make the player's number char
    ldr x5, =winner_string
    strb w16, [x5, #15]
    ldr x0, =winner_string
    bl nullwrite
    // exit the program
    // exit back to the OS
    mov x8, #93
    mov x0, #0
    svc 0
.data
deck:
   .fill 52
first_pile:
   .fill 13
second_pile:
   .fill 13
third_pile:
   .fill 13
fourth_pile:
   .fill 13
club_string:
   .asciz "Player  :    Club    +=      \n"
heart_string:
   .asciz "Player  :    Heart -   +=      \n"
spade_string:
   .asciz "Player  :    Spade    -=      \n"
diamond_string:
   .asciz "Player  :    Diamond -   -=      \n"
winner_string:
   .asciz "Winner: Player   \n"
draw_string:
   .asciz "No winner this round\n"

// end of program
