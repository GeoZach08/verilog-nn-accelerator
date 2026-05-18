module mac_unit ( output zero_mul,zero_add,ovf_mul,ovf_add,
                  output [31:0] total_result,
                  input [31:0] op1,op2,op3 );

wire [31:0] mult_result;

alu alu_mult (
.op1(op1),
.op2(op2),
.alu_op(4'b0110), 
.result(mult_result),
.zero(zero_mul),
.ovf(ovf_mul) );

alu alu_add (
.op1(mult_result), 
.op2(op3),         
.alu_op(4'b0100),  
.result(total_result),
.zero(zero_add),
.ovf(ovf_add));

endmodule
