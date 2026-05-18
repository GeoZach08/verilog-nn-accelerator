module calc_enc (
output [3:0] alu_op,  
input btnl, btnr, btnd);

wire not_btnl, not_btnr, not_btnd; 
wire w1, w2, w3;          
wire w4;                 
wire w5, w6, w7, w8;      
wire w9, w10;             

not (not_btnl, btnl);
not (not_btnr, btnr);
not (not_btnd, btnd);


and(w1,not_btnl,btnd);
and(w2,btnl,btnr);
and(w3,w2,not_btnd);
or(alu_op[0],w1,w3);

or(w4,not_btnr,not_btnd);
and(alu_op[1],btnl,w4);

and(w5,not_btnl,btnr);
xor(w6,btnr,btnd);
not(w7,w6);
and(w8,btnl,w7);
or(alu_op[2],w5,w8);

and(w9,btnl,btnr);
and(w10,btnl,btnd);
or(alu_op[3],w9,w10);

endmodule

