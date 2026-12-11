.globl classify

.text
classify:
    # =====================================
    # COMMAND LINE ARGUMENTS
    # =====================================
    # Args:
    #   a0 (int)    argc
    #   a1 (char**) argv
    #   a2 (int)    print_classification, if this is zero, 
    #               you should print the classification. Otherwise,
    #               this function should not print ANYTHING.
    # Returns:
    #   a0 (int)    Classification
    # Exceptions:
    # - If there are an incorrect number of command line args,
    #   this function terminates the program with exit code 89.
    # - If malloc fails, this function terminats the program with exit code 88.
    #
    # Usage:
    #   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>






    # Check argc == 5
    li t0, 5
    bne a0, t0, error_89

    # Prologue (36 bytes for ra, s0-s7 + 24 bytes for 6 matrix dimensions)
    addi sp, sp, -60
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)
    sw s5, 24(sp)
    sw s6, 28(sp)
    sw s7, 32(sp)

    mv s0, a1       # s0 = argv
    mv s1, a2       # s1 = print_classification flag

    # =====================================
    # LOAD MATRICES
    # =====================================
    # Stack layout for dimensions:
    #   36(sp): m0_rows,    40(sp): m0_cols
    #   44(sp): m1_rows,    48(sp): m1_cols
    #   52(sp): input_rows, 56(sp): input_cols

    # Load pretrained m0
    lw a0, 4(s0)
    addi a1, sp, 36
    addi a2, sp, 40
    jal read_matrix
    mv s2, a0       # s2 = m0

    # Load pretrained m1
    lw a0, 8(s0)
    addi a1, sp, 44
    addi a2, sp, 48
    jal read_matrix
    mv s3, a0       # s3 = m1

    # Load input matrix
    lw a0, 12(s0)
    addi a1, sp, 52
    addi a2, sp, 56
    jal read_matrix
    mv s4, a0       # s4 = input

    # =====================================
    # RUN LAYERS
    # =====================================
    # 1. LINEAR LAYER:    m0 * input
    # Allocate hidden_layer (m0_rows * input_cols * 4 bytes)
    lw t0, 36(sp)
    lw t1, 56(sp)
    mul a0, t0, t1
    slli a0, a0, 2
    jal malloc
    beq a0, x0, error_88
    mv s5, a0       # s5 = hidden_layer

    mv a0, s2
    lw a1, 36(sp)
    lw a2, 40(sp)
    mv a3, s4
    lw a4, 52(sp)
    lw a5, 56(sp)
    mv a6, s5
    jal matmul

    # 2. NONLINEAR LAYER: ReLU(m0 * input)
    mv a0, s5
    lw t0, 36(sp)
    lw t1, 56(sp)
    mul a1, t0, t1
    jal relu

    # 3. LINEAR LAYER:    m1 * ReLU(m0 * input)
    # Allocate scores (m1_rows * input_cols * 4 bytes)
    lw t0, 44(sp)
    lw t1, 56(sp)
    mul a0, t0, t1
    slli a0, a0, 2
    jal malloc
    beq a0, x0, error_88
    mv s6, a0       # s6 = scores

    mv a0, s3
    lw a1, 44(sp)
    lw a2, 48(sp)
    mv a3, s5
    lw a4, 36(sp)
    lw a5, 56(sp)
    mv a6, s6
    jal matmul

    # =====================================
    # WRITE OUTPUT
    # =====================================
    # Write output matrix
    lw a0, 16(s0)
    mv a1, s6
    lw a2, 44(sp)
    lw a3, 56(sp)
    jal write_matrix

    # =====================================
    # CALCULATE CLASSIFICATION/LABEL
    # =====================================
    # Call argmax
    mv a0, s6
    lw t0, 44(sp)
    lw t1, 56(sp)
    mul a1, t0, t1
    jal argmax
    mv s7, a0       # s7 = classification

    # Print classification (only if a2 == 0)
    bne s1, x0, skip_print
    mv a1, s7
    jal print_int

    # Print newline afterwards for clarity
    li a1, '\n'
    jal print_char

skip_print:
    # Free all allocated memory
    mv a0, s2
    jal free
    mv a0, s3
    jal free
    mv a0, s4
    jal free
    mv a0, s5
    jal free
    mv a0, s6
    jal free

    # Return classification in a0
    mv a0, s7

    # Epilogue
    lw s7, 32(sp)
    lw s6, 28(sp)
    lw s5, 24(sp)
    lw s4, 20(sp)
    lw s3, 16(sp)
    lw s2, 12(sp)
    lw s1, 8(sp)
    lw s0, 4(sp)
    lw ra, 0(sp)
    addi sp, sp, 60
    ret

error_88:
    li a1, 88
    jal exit2

error_89:
    li a1, 89
    jal exit2
