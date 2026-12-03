// da cpu :3
module cpu(
	input logic clk,
	input logic rst_n, 
	input logic [17:0] SW,
	output logic [31:0] io2_out
);

	logic [31:0] inst_ram [4095:0];
	initial $readmemh("mow.txt", inst_ram);
	
	logic [11:0] PC_FETCH;
	logic [31:0] instruction_EX;
	
	logic [11:0] PC_EX;

	logic [1:0] pcsrc_EX;

	logic stall_FETCH;
	logic stall_EX;
	
	// mux's of the cpu
	logic [31:0] GPIO_in;
	logic [31:0] regsel_mux;
	logic [31:0] alu_mux;
	
	// instruction decoder :3
	logic [6:0] funct7;
	logic [4:0] rs2;
	logic [4:0] rs1;
	logic [2:0] funct3;
	logic [4:0] rd;
	logic [6:0] opcode;
	logic [11:0] imm12;
	logic [19:0] imm20;
	
	logic [11:0] branch_addr_EX;
	logic [11:0] jal_addr_EX;
	logic [11:0] jalr_addr_EX;
	
	logic [12:0] branch_offset_EX;
	logic [19:0] jal_offset_EX;
	logic [11:0] jalr_offset_EX;
	
	logic [31:0] R;
	
	instruction_decoder ins_d(
		// input
		.instruction_EX(instruction_EX),
		
		// output
		.funct7(funct7),
		.rs2(rs2),
		.rs1(rs1),
		.funct3(funct3),
		.rd(rd),
		.opcode(opcode),
		.imm12(imm12),
		.imm20(imm20),
		.branch_offset_EX(branch_offset_EX),
		.jal_offset_EX(jal_offset_EX),
		.jalr_offset_EX(jalr_offset_EX)
	);
	
	assign branch_addr_EX = PC_EX + {branch_offset_EX[12],branch_offset_EX[12:2]};
	assign jal_addr_EX = PC_EX + jal_offset_EX[13:2];
	
	logic [31:0] imm12_ext;
	
	// extend imm12 to 32 bit
	assign imm12_ext = {{20{imm12[11]}}, imm12};
	
	// zero extend switch values
	assign GPIO_in = {14'b0, SW};
	
	// control unit :3
	logic alusrc_EX;
	logic [1:0] regsel_EX;
	logic [3:0] aluop_EX;
	logic regwrite_EX;
	logic GPIO_we;
	control_unit ctr_u(
		// input
		.opcode(opcode),
		.funct3(funct3),
		.funct7(funct7),
		.csr(imm12),
		.stall_EX(stall_EX),
		.R(R),
		
		// output
		.alusrc_EX(alusrc_EX),
		.regsel_EX(regsel_EX),
		.aluop_EX(aluop_EX),
		.regwrite_EX(regwrite_EX),
		.GPIO_we(GPIO_we),
		.stall_FETCH(stall_FETCH),
		.pcsrc_EX(pcsrc_EX)
	);
	
	logic [1:0] regsel_wb;
	logic [31:0] R_wb;
	logic [31:0] imm20_wb;
	
	// reg file :3
	logic [31:0] readdata1;
	logic [31:0] readdata2;
	logic [4:0] regdest_wb;	// pipeline register for writeaddr
	logic regwrite_wb;	// pipeline register for we
	
	regfile reg_f(
		// input
		.clk(clk),
		.we(regwrite_wb),
		.readaddr1(rs1),
		.readaddr2(rs2),
		.writeaddr(regdest_wb),
		.writedata(regsel_mux),
		
		// output
		.readdata1(readdata1),
		.readdata2(readdata2)
	);
	
	assign jalr_addr_EX = readdata1[11:0] + 
			      {{2{jalr_offset_EX[11]}}, jalr_offset_EX[11:2]};
	
	// mux for alu B input
	assign alu_mux = alusrc_EX ? imm12_ext : readdata2;
	
	
	// alu :3
	alu alu_f(
		// input
		.A(readdata1),
		.B(alu_mux),
		.op(aluop_EX),
		
		// output
		.R(R)
	);
	
	
	// loop back to writedata function in regfile
	assign regsel_mux = (regsel_wb == 2'b00) ? GPIO_in :
			    (regsel_wb == 2'b01) ? {imm20_wb, 12'b0} :
			    (regsel_wb == 2'b10) ? R_wb :
			    (regsel_wb == 2'b11) ? {20'b0, PC_EX + 12'b1} :
			    			   32'b0;
	

	
	// PC :D
	always_ff @(posedge clk) begin
		if (~rst_n) begin
			PC_FETCH <= 12'd0;
			PC_EX <= 12'd0;
			instruction_EX <= 32'd0;
			stall_EX <= 1'b0;
			regdest_wb <= 5'd0;
			regwrite_wb <= 1'b0;
			regsel_wb <= 2'b00;
			R_wb <= 32'd0;
			imm20_wb <= 20'd0;
		end else begin
			PC_EX <= PC_FETCH;
			
			if (stall_FETCH) begin
			    instruction_EX <= 32'h00000013; // addi x0, x0, 0
			end
			else begin
			    instruction_EX <= inst_ram[PC_FETCH];
			end

			stall_EX <= stall_FETCH;
			regdest_wb <= rd;
			regwrite_wb <= regwrite_EX;
			regsel_wb <= regsel_EX;
			R_wb <= R;
			imm20_wb <= imm20;

			PC_FETCH <= (pcsrc_EX == 2'b00) ? PC_FETCH + 1'b1 :
				    (pcsrc_EX == 2'b01) ? branch_addr_EX :
				    (pcsrc_EX == 2'b10) ? jal_addr_EX :
				    (pcsrc_EX == 2'b11) ? jalr_addr_EX :
						          PC_FETCH + 1'b1;

			if (GPIO_we) begin
			    io2_out <= readdata1;
			end
		end
	end
endmodule
