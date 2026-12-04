// meow :3
module control_unit(
	input [6:0]	opcode,
	input [2:0]	funct3,
	input [6:0]	funct7,
	input [11:0]	csr,
	input 		stall_EX,
	input [31:0]	R,
	
	output logic 		alusrc_EX,
	output logic [1:0]	regsel_EX,
	output logic [3:0]	aluop_EX,
	output logic		regwrite_EX,
	output logic		GPIO_we,
	output logic		stall_FETCH,
	output logic [1:0]	pcsrc_EX

);
// So controlling!! o_0
always_comb begin
	// most assigments to _EX is lowk redundant but we ball
	aluop_EX = 4'b0000;
	alusrc_EX  = 1'b0;
	regsel_EX  = 2'b00;
	regwrite_EX = 1'b0;
	GPIO_we    = 1'b0;
	stall_FETCH = 1'b0;
    	pcsrc_EX = 2'b00;
	
	if (stall_EX == 1'b1) begin
		stall_FETCH = 1'b0;
		regwrite_EX = 1'b0;
	end
	// r-type instruction
	else if (opcode == 7'h33) begin
		alusrc_EX  = 1'b0;
		regsel_EX = 2'b10;
		regwrite_EX = 1'b1;
		GPIO_we    = 1'b0;

		if (funct3 == 3'b000) begin
			if (funct7 == 7'h0) begin	// add
				aluop_EX = 4'b0011;
			end

			else if (funct7 == 7'h20) begin	// sub
				aluop_EX = 4'b0100;
			end

			else if (funct7 == 7'h1) begin	// mul
				aluop_EX = 4'b0101;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b010) begin
			if (funct7 == 7'h0) begin	// slt
				aluop_EX = 4'b1100;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end


		else if (funct3 == 3'b111) begin
			if (funct7 == 7'h0) begin	// and
				aluop_EX = 4'b0000;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b001) begin
			if (funct7 == 7'h0) begin	// sll
				aluop_EX = 4'b1000;
			end

			else if (funct7 == 7'h1) begin	// mulh
				aluop_EX = 4'b0110;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b011) begin
			if (funct7 == 7'h1) begin	// mulhu
				aluop_EX = 4'b0111;
			end

			else if (funct7 == 7'h0) begin	// sltu
				aluop_EX = 4'b1101;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b110) begin	// or
			if (funct7 == 7'h0) begin
				aluop_EX = 4'b0001;
			end
			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b100) begin	// xor
			if (funct7 == 7'h0) begin
				aluop_EX = 4'b0010;
			end
			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b101) begin
			if (funct7 == 7'h0) begin	// srl
				aluop_EX = 4'b1001;
			end

			else if (funct7 == 7'h20) begin	// sra
				aluop_EX = 4'b1010;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else begin
			regwrite_EX = 1'b0;
		end

	end

	// i-type instruction
	else if (opcode == 7'h13) begin
		regwrite_EX = 1'b1;
		alusrc_EX = 1'b1;
		regsel_EX = 2'b10;

		if (funct3 == 3'b111) begin		// andi
			aluop_EX = 4'b0000;
		end

		else if (funct3 == 3'b001) begin
			if (funct7 == 7'h0) begin	// slli
				aluop_EX = 4'b1000;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else if (funct3 == 3'b000) begin	// addi
			aluop_EX = 4'b0011;
		end

		else if (funct3 == 3'b110) begin	// ori
			aluop_EX = 4'b0001;
		end

		else if (funct3 == 3'b100) begin	// xori
			aluop_EX = 4'b0010;
		end

		else if (funct3 == 3'b101) begin
			if (funct7 == 7'h0) begin	// srli
				aluop_EX = 4'b1001;
			end

			else if (funct7 == 7'h20) begin	// srai
				aluop_EX = 4'b1010;
			end

			else begin
				regwrite_EX = 1'b0;
			end
		end

		else begin
			regwrite_EX = 1'b0;
		end	
	end
	
	// u-type instruction
	else if (opcode == 7'h37) begin
		GPIO_we    = 1'b0;
		regwrite_EX = 1'b1;
		regsel_EX = 2'b01;			// lui	
	end

	// da silly ones
	else if (opcode == 7'h73 && funct3 == 3'b001) begin
		if (csr == 12'hf02) begin		// csrrw HEX
			regwrite_EX = 1'b0;
			GPIO_we = 1'b1;
		end

		else if (csr == 12'hf00) begin		// csrrw SW
			regsel_EX = 2'b00;
			regwrite_EX = 1'b1;
			GPIO_we = 1'b0;
		end

		else begin
			regwrite_EX = 1'b0;
		end
	end
	
	// b-type
	else if (opcode == 7'h63) begin
		if (funct3 == 3'b000) begin		// beq
			aluop_EX = 4'b0100;
			if (R == 32'b0) begin
				pcsrc_EX = 2'b01;
				stall_FETCH = 1'b1;
			end
		end
		else if (funct3 == 3'b001) begin		// bne
			aluop_EX = 4'b0100;
			if (R != 32'b0) begin
				pcsrc_EX = 2'b01;
				stall_FETCH = 1'b1;
			end
		end
		else if (funct3 == 3'b100) begin		// blt
			aluop_EX = 4'b1100;
			if (R == 32'b1) begin
				pcsrc_EX = 2'b01;
				stall_FETCH = 1'b1;
			end
		end
		else if (funct3 == 3'b101) begin		// bge
			aluop_EX = 4'b1100;
			if (R == 32'b0) begin
				pcsrc_EX = 2'b01;
				stall_FETCH = 1'b1;
			end
		end
		else if (funct3 == 3'b110) begin		// bltu
			aluop_EX = 4'b1101;
			if (R == 32'b1) begin
				pcsrc_EX = 2'b01;
				stall_FETCH = 1'b1;
			end
		end
		else if (funct3 == 3'b111) begin		// bgeu
			aluop_EX = 4'b1101;
			if (R == 32'b0) begin
				pcsrc_EX = 2'b01;
				stall_FETCH = 1'b1;
			end
		end
		
	end
	
	// jumps
	else if (opcode == 7'h6f) begin			// jal
		regsel_EX = 2'b11;
		pcsrc_EX = 2'b10;
		stall_FETCH = 1'b1;
		regwrite_EX = 1'b1;
	end
	else if (opcode == 7'h67) begin			// jalr
		regsel_EX = 2'b11;
		pcsrc_EX = 2'b11;
		stall_FETCH = 1'b1;
		regwrite_EX = 1'b1;
	end
end
endmodule
