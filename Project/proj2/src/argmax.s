.globl argmax

.text
# =================================================================
# FUNCTION: Given a int vector, return the index of the largest
#	element. If there are multiple, return the one
#	with the smallest index.
# Arguments:
# 	a0 (int*) is the pointer to the start of the vector
#	a1 (int)  is the # of elements in the vector
# Returns:
#	a0 (int)  is the first index of the largest element
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 77.
# =================================================================
argmax:

    # if length < 1, exit with code 77
    li t0, 1
    blt a1, t0, error

    # t1 = loop index i
    li t1, 0
    # a2 = max, initialized to the first element so all-negative arrays work
    lw a2, 0(a0)
    # a3 = max_index
    li a3, 0


loop_start:
    bge t1, a1, loop_end

    slli t2, t1, 2
    add t2, t2, a0
    lw t3, 0(t2)

    # if array[i] <= max, leave it alone
    bge a2, t3, loop_continue

    # otherwise max = array[i], max_index = i
    addi a2, t3, 0
    addi a3, t1, 0


loop_continue:
    addi t1, t1, 1
    j loop_start

loop_end:
    addi a0, a3, 0
    ret

error:
    li a1, 77
    jal exit2