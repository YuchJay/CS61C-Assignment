.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
# 	a0 (int*) is the pointer to the array
#	a1 (int)  is the # of elements in the array
# Returns:
#	None
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 78.
# ==============================================================================
relu:
    # if length < 1, exit with code 78
    li t0, 1
    blt a1, t0, error

    # t1 = loop index i
    li t1, 0

loop_start:
    # stop when i >= length
    bge t1, a1, loop_end

    # t2 = address of array[i]
    slli t2, t1, 2
    add t2, a0, t2
    lw t3, 0(t2)

    # if array[i] >= 0, leave it alone
    bge t3, zero, loop_continue

    # otherwise array[i] = 0
    sw zero, 0(t2)

loop_continue:
    addi t1, t1, 1
    j loop_start

loop_end:
    ret

error:
    li a1, 78
    jal exit2
