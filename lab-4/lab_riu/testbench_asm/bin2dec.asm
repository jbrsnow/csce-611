# Copyright jbrsnow 2026
#
# Reads an unsigned 18-bit integer from the switches (io0) and shows its
# square root on the HEX displays (io2) in (8,5) base-10 fixed point.
#
# The square root is found one bit at a time in (32,22) binary fixed point.
# The square of a (32,22) number is (64,44), so the input, written in
# (64,44), has an upper word of (input << 12) and a lower word of 0.
#
# t0 -> input (upper word of the target in (64,44))
# t1 -> step
# t2 -> guess
# t3 -> trial = guess + step
# t4 -> trial^2 high word
# t5 -> trial^2 low word

.text

main:
	csrrw t0, 0xf00, x0		# read switches
	slli t0, t0, 14			# keep only the low 18 bits
	srli t0, t0, 2			# net result: input << 12

	li t2, 0			# guess = 0
	li t1, 0x40000000		# step = 256 in (32,22)

loop:
	add t3, t2, t1			# trial = guess + step
	mulhu t4, t3, t3
	mul t5, t3, t3

	bltu t4, t0, keep		# trial^2 < input
	bne t4, t0, next		# trial^2 > input
	bne t5, zero, next		# trial^2 > input (by the low word)

keep:
	mv t2, t3			# guess = trial

next:
	srli t1, t1, 1			# step / 2
	bne t1, zero, loop

# Scale to base 10: a0 = round(guess * 100000 / 2^22)
	li t1, 100000
	mul t3, t2, t1			# product, low word
	mulhu t4, t2, t1		# product, high word
	li t1, 0x200000			# 0.5 in (32,22)
	add t5, t3, t1			# add 0.5 to round
	sltu t6, t5, t3			# carry out of the low word
	add t4, t4, t6
	slli t4, t4, 10			# shift the 64-bit value right by 22
	srli t5, t5, 22
	or a0, t4, t5

# Binary to BCD, one decimal digit per HEX display
	lui t2, 0xCCCCD
	addi t2, t2, -819		# t2 = 0xCCCCCCCD (divide by 10 const)
	addi t4, x0, 10
	addi t5, x0, 0			# BCD result

	# digit 0
	mulhu t1, a0, t2
	srli t1, t1, 3			# t1 = a0 / 10
	mul t3, t1, t4
	sub t3, a0, t3			# t3 = a0 % 10
	or t5, t5, t3
	add a0, t1, x0

	# digit 1
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 4
	or t5, t5, t3
	add a0, t1, x0

	# digit 2
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 8
	or t5, t5, t3
	add a0, t1, x0

	# digit 3
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 12
	or t5, t5, t3
	add a0, t1, x0

	# digit 4
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 16
	or t5, t5, t3
	add a0, t1, x0

	# digit 5
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 20
	or t5, t5, t3
	add a0, t1, x0

	# digit 6
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 24
	or t5, t5, t3
	add a0, t1, x0

	# digit 7
	mulhu t1, a0, t2
	srli t1, t1, 3
	mul t3, t1, t4
	sub t3, a0, t3
	slli t3, t3, 28
	or t5, t5, t3

	csrrw x0, 0xf02, t5		# write HEX displays

	j main				# read the switches again
