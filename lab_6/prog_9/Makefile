# Define the object files that are need for the final executable file
OBJS = main.o

# build the main executable
main: $(OBJS)
	ld -o main $(OBJS)

# This command line uses "%" which is a wildcard character
#    to refer to all .s and .o files
%.o : %.s
    # $@ = output file, $< = source file
	as -g -o main.o main.s
