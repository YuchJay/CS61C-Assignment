.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int vectors
# Arguments:
#   a0 (int*) is the pointer to the start of v0
#   a1 (int*) is the pointer to the start of v1
#   a2 (int)  is the length of the vectors
#   a3 (int)  is the stride of v0
#   a4 (int)  is the stride of v1
# Returns:
#   a0 (int)  is the dot product of v0 and v1
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 75.
# - If the stride of either vector is less than 1,
#   this function terminates the program with error code 76.
# =======================================================
dot:
    # if length < 1, exit with code 75
    li t0, 1
    blt a2, t0, error1

    # if stride of v0 or v1 < 1, exit with code 76
    blt a3, t0, error2
    blt a4, t0, error2

    # t1 = loop index i, t2 = sum
    li t1, 0
    li t2, 0

loop_start:
    # stop when i >= length
    bge t1, a2, loop_end

    # t3 = address of v0[i * stride0], t4 = address of v1[i * stride1]
    mul t3, t1, a3
    slli t3, t3, 2
    mul t4, t1, a4
    slli t4, t4, 2
    add t3, a0, t3
    add t4, a1, t4

    # multiply
    lw t5, 0(t3)
    lw t6, 0(t4)
    mul t5, t5, t6
    add t2, t2, t5

    addi t1, t1, 1
    j loop_start

loop_end:
    addi a0, t2, 0
    ret

error1:
    li a1, 75
    jal exit2

error2:
    li a1, 76
    jal exit2
