module calc (
output [15:0] led,
input clk,            
input btnc, btnac, btnl, btnr, btnd,
input [15:0] sw );

reg [15:0] accumulator;
wire [31:0] op1;    
wire [31:0] op2;    
wire [31:0] result; 
wire [3:0] alu_op; 
wire zero, ovf;     
assign op1 = { {16{accumulator[15]}}, accumulator };
assign op2 = { {16{sw[15]}}, sw };

alu my_alu (
.op1(op1),
.op2(op2),
.alu_op(alu_op),
.result(result),
.zero(zero),
.ovf(ovf));

calc_enc my_encoder (
.alu_op(alu_op),
.btnl(btnl),
.btnr(btnr),
.btnd(btnd));

always @(posedge clk) begin
if (btnac == 1'b1) begin
accumulator <= 16'b0;    
end 
else if (btnc == 1'b1) begin
accumulator <= result[15:0]; 
end
end
assign led = accumulator;

endmodule

