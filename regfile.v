module regfile
#(parameter DATAWIDTH=32)
               ( output [DATAWIDTH-1:0] readData1, readData2,readData3,readData4,
                input clk,resetn,write,
                input [3:0] readReg1,readReg2,readReg3,readReg4,writeReg1,writeReg2,
                input [DATAWIDTH-1:0] writeData1,writeData2 );


reg [DATAWIDTH-1:0] registers [15:0];
integer i;

assign readData1 = registers[readReg1];
assign readData2 = registers[readReg2];
assign readData3 = registers[readReg3];
assign readData4 = registers[readReg4];

always @(posedge clk or negedge resetn) begin
if(!resetn) begin
for(i=0; i<16; i=i+1)
registers[i]<=0 ; end
else begin
if(write) begin
registers[writeReg1]<=writeData1;

if(writeReg1!=writeReg2) begin
registers[writeReg2]<=writeData2;
end
end
end
end
endmodule

