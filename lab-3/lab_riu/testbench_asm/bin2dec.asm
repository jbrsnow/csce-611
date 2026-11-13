#B2D in mars but it dont matter o_0
.text

csrrw a0, 0xf00, x0


lui t2, 0xCCCCD
addi t2, t2, -819 		# t2 = 0xCCCCCCCD (divide by 10 const)
addi t4, x0, 10
addi t5, x0, 0 			#BCD result


#digit 0
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
or t5, t5, t3
add a0, t1, x0

#digit 1
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 4
or t5, t5, t3
add a0, t1, x0

#digit 2
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 8
or t5, t5, t3
add a0, t1, x0

#digit 3
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 12
or t5, t5, t3
add a0, t1, x0

#digit 4
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 16
or t5, t5, t3
add a0, t1, x0

#digit 5
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 20
or t5, t5, t3
add a0, t1, x0

#digit 6
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 24
or t5, t5, t3
add a0, t1, x0

#digit 7
mulhu t1, a0, t2
srli t1, t1, 3
mul t3, t1, t4
sub t3, a0, t3
slli t3, t3, 28
or t5, t5, t3
add a0, t1, x0

csrrw x0, 0xf02, t5 #GPIO output


