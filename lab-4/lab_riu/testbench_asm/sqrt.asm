.text

main:
    # Read input from GPIO
    csrrw x10, 0xf00, x0


    addi x7, x0, 0
    li x6, 33554432       # Initial step = 2^25

loop:
    # Calculate guess^2 (64-bit)
    mul x28, x7, x7
    mulhu x30, x7, x7

    beq x6, x0, exit

    # Compare full 64-bit square against input * 2^32
    bltu x10, x30, lower
    bltu x30, x10, upper

    # High words equal: check low word
    beq x28, x0, exit
    j lower

upper:
    add x7, x7, x6
    srli x6, x6, 1
    j loop

lower:
    # Decrease guess
    sub x7, x7, x6
    srli x6, x6, 1
    j loop

exit:
    add x10, x7, x0

    li x7, 100000

    # 64-bit multiplication: sqrt * 100000
    mul x28, x10, x7
    mulhu x6, x10, x7

    # Round to nearest
    addi x29, x28, 32768
    sltu x30, x29, x28
    add x6, x6, x30

    # Divide by 65536 (2^16)
    slli x6, x6, 16
    srli x29, x29, 16
    or x10, x6, x29

    lui x7, 0xCCCCD
    addi x7, x7, -819     # 0xCCCCCCCD

    addi x29, x0, 10
    addi x30, x0, 0       # BCD result

    # Digit 0
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    or x30, x30, x28
    add x10, x6, x0

    # Digit 1
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 4
    or x30, x30, x28
    add x10, x6, x0

    # Digit 2
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 8
    or x30, x30, x28
    add x10, x6, x0

    # Digit 3
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 12
    or x30, x30, x28
    add x10, x6, x0

    # Digit 4
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 16
    or x30, x30, x28
    add x10, x6, x0

    # Digit 5
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 20
    or x30, x30, x28
    add x10, x6, x0

    # Digit 6
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 24
    or x30, x30, x28
    add x10, x6, x0

    # Digit 7
    mulhu x6, x10, x7
    srli x6, x6, 3
    mul x28, x6, x29
    sub x28, x10, x28
    slli x28, x28, 28
    or x30, x30, x28

    # Send BCD result to GPIO
    csrrw x0, 0xf02, x30

exit_end:
    j exit_end
