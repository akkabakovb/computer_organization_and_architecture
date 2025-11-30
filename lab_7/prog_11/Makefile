# Define the object files you need for the final executable
OBJS = main.o fibonacci.o itoa.o write.o pow.o 
# The next line uses % which is a wildcard char to refer to all .s and .o files
%.o : %.s
    # $< = source file, $@ = output file
	as $< -g -o $@

# build the main executable
main: $(OBJS)
	ld -o main $(OBJS)
clean:
	rm -f $(OBJS) main
