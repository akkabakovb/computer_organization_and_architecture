#include <stdio.h>
#include <stdlib.h>        // standard library for puts() and rand() functions
#include <time.h>          // using time function for seeding the random number
                           //     generator

void  coin_flip();

int  main() {
    srand( time( 0 ) );               // initialize the random number generator
    for ( int i = 0; i < 5; ++i ) {   // loop 5 time
        coin_flip();                  // call the coin flip function
    }
    return 0;
}

void  coin_flip() {
    int c = rand() % 2;          // get a random number and get the remainder
                                 //    after dividing by 2
    if (c != 0)                  // test if even
        puts("heads");           // on even, print heads
    else
        puts("tails");           // on odd, print tails
}
