// The double slash sign is the comment marker. In assembly, we will use these
// on almost every line. They are the only way to keep things logical.

// The next line tells the linker that a function is available in a file.
.global _start

// Every program needs a _start label.  This is where the program will start.
// It does not need to be at the top of the file. Maybe there is another
// function above this. Notice that a label is defined by text followed by a
// colon.
_start:

// The next line is a valid command though it is not going to do much for us.
// The operation code is "add" which will add two numbers. The three operands,
// x1, x2, and x3, are registers. We will talk about them in the next
// assignment. Generally, we indent op-codes one tab so that they do not look
// like labels.
    add   x1, x2, x3    // Add registers x2 and x3 and store results in reg x1


// The next line is a section marker. Even though it looks like the global
// directive, this just tells the assembler/compiler what data will be loaded
// when the program is loaded into memory.
.data

// Within the data section, we will use labels to label data in the same way
// we can label operations. There are multiple data types but for this
// example, we will label a "Hello World" string as hello. The .ascii is a
// data type that will tell the compiler how to interpret the data.
hello:		.ascii		"Hello World"
