module alu ( output reg zero,ovf, 
             output reg [31:0] result,
             input [31:0] op1, op2, 
             input [3:0] alu_op);

parameter[3:0] ALUOP_AND = 4'b1000;
parameter[3:0] ALUOP_OR = 4'b1001;
parameter[3:0] ALUOP_NOR = 4'b1010;
parameter[3:0] ALUOP_NAND = 4'b1011;
parameter[3:0] ALUOP_XOR = 4'b1100;
parameter[3:0] ALUOP_ADD = 4'b0100;
parameter[3:0] ALUOP_SUB = 4'b0101;
parameter[3:0] ALUOP_MULT = 4'b0110;
parameter[3:0] ALUOP_SRL = 4'b0000;
parameter[3:0] ALUOP_SLL = 4'b0001;
parameter[3:0] ALUOP_SRA = 4'b0010;
parameter[3:0] ALUOP_SLA = 4'b0011;
reg [63:0] temp_mult;


always @* begin
zero=1'b0;
ovf=1'b0;
result = 32'b0;
temp_mult = 64'b0;

case(alu_op)
ALUOP_AND: result = op1 & op2;
ALUOP_OR:  result = op1 | op2;
ALUOP_NOR: result = ~(op1 | op2);
ALUOP_NAND: result = ~(op1 & op2);
ALUOP_XOR: result = op1 ^ op2;
ALUOP_SRL: result = op1>>op2;
ALUOP_SLL: result = op1<<op2;
ALUOP_SRA: result = $signed(op1)>>>op2;
ALUOP_SLA: result = $signed(op1)<<<op2;

ALUOP_ADD: begin
result=op1+op2;
if(op1[31]==op2[31] && result[31]!=op1[31])
ovf=1'b1;
end

ALUOP_SUB: begin 
result=op1-op2;
if(op1[31]!=op2[31] && result[31]!=op1[31])
ovf=1'b1;
end

ALUOP_MULT: begin
temp_mult = $signed(op1) * $signed(op2);
result = temp_mult[31:0];
if ( temp_mult[63:31] != {33{result[31]}} ) 
ovf = 1'b1;
end
default: result = 32'b0;
endcase

if (result == 32'b0)
zero = 1'b1;

end
endmodule
