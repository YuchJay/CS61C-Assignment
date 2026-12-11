.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
# 	d = matmul(m0, m1)
# Arguments:
# 	a0 (int*)  is the pointer to the start of m0 
#	a1 (int)   is the # of rows (height) of m0
#	a2 (int)   is the # of columns (width) of m0
#	a3 (int*)  is the pointer to the start of m1
# 	a4 (int)   is the # of rows (height) of m1
#	a5 (int)   is the # of columns (width) of m1
#	a6 (int*)  is the pointer to the the start of d
# Returns:
#	None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 72.
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 73.
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 74.
# =======================================================
matmul:
    # Error checks (in top-to-bottom order)
    li t0, 1
    blt a1, t0, error_72
    blt a2, t0, error_72
    blt a4, t0, error_73
    blt a5, t0, error_73
    bne a2, a4, error_74

    # Prologue
    addi sp, sp, -36
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)
    sw s5, 24(sp)
    sw s6, 28(sp)
    sw s7, 32(sp)

    # Save arguments in callee-saved registers
    mv s0, a0       # s0 = pointer to current row of m0 (&m0[i][0])
    mv s1, a1       # s1 = height of m0 (rows)
    mv s2, a2       # s2 = width of m0 (= height of m1, dot length)
    mv s3, a3       # s3 = pointer to start of m1
    mv s4, a5       # s4 = width of m1 (cols, dot stride for m1)
    mv s5, a6       # s5 = pointer to current element of d

    li s6, 0        # s6 = outer loop index i

outer_loop_start:
    bge s6, s1, outer_loop_end
    li s7, 0        # s7 = inner loop index j

inner_loop_start:
    bge s7, s4, inner_loop_end

    # Call dot(v0=&m0[i][0], v1=&m1[0][j], len=m0_cols, stride0=1, stride1=m1_cols)
    mv a0, s0
    slli t0, s7, 2
    add a1, s3, t0
    mv a2, s2
    li a3, 1
    mv a4, s4
    jal dot

    # Store result into d[i][j] and advance d pointer
    sw a0, 0(s5)
    addi s5, s5, 4

    addi s7, s7, 1
    j inner_loop_start

inner_loop_end:
    # Advance s0 to next row of m0: s0 += m0_cols * 4
    slli t0, s2, 2
    add s0, s0, t0

    addi s6, s6, 1
    j outer_loop_start

outer_loop_end:
    # Epilogue
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    lw s5, 24(sp)
    lw s6, 28(sp)
    lw s7, 32(sp)
    addi sp, sp, 36
    ret

error_72:
    li a1, 72
    jal exit2

error_73:
    li a1, 73
    jal exit2

error_74:
    li a1, 74
    jal exit2
