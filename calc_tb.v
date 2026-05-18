`timescale 1ns / 1ps

module calc_tb;
reg clk;
reg btnc;
reg btnac;
reg btnl;
reg btnr;
reg btnd;
reg [15:0] sw;
wire [15:0] led;

calc uut (
.clk(clk), 
.btnc(btnc), 
.btnac(btnac), 
.btnl(btnl), 
.btnr(btnr), 
.btnd(btnd), 
.sw(sw), 
.led(led));

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        btnc = 0;
        btnac = 0;
        btnl = 0;
        btnr = 0;
        btnd = 0;
        sw = 16'h0000;

        #100;
        $display("Step 1: Resetting Accumulator...");
        btnac = 1;
        #10; 
        btnac = 0;
        #10;
        if (led !== 16'h0000) 
            $display("ERROR at Reset: Expected 0000, Got %h", led);
        else 
            $display("PASS: Reset -> Result: %h", led);

        sw = 16'h285a;
        {btnl, btnr, btnd} = 3'b010; 
        #10;          
        btnc = 1;    
        #10;          
        btnc = 0;    
        #10;          
        
        if (led === 16'h285a) 
            $display("PASS: ADD   (0 + 285a) -> Result: %h", led);
        else 
            $display("FAIL: ADD   Expected 285a, Got %h", led);

        sw = 16'h04c8;
        {btnl, btnr, btnd} = 3'b111; 
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'h2c92) 
            $display("PASS: XOR   (285a ^ 04c8) -> Result: %h", led);
        else 
            $display("FAIL: XOR   Expected 2c92, Got %h", led);

        sw = 16'h0005;
        {btnl, btnr, btnd} = 3'b000; 
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'h0164) 
            $display("PASS: SRL   (2c92 >> 5) -> Result: %h", led);
        else 
            $display("FAIL: SRL   Expected 0164, Got %h", led);

        sw = 16'ha085;
        {btnl, btnr, btnd} = 3'b101; 
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'h5e1a) 
            $display("PASS: NOR   ~(0164 | a085) -> Result: %h", led);
        else 
            $display("FAIL: NOR   Expected 5e1a, Got %h", led);


        sw = 16'h07fe;
        {btnl, btnr, btnd} = 3'b100; 
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'h13cc) 
            $display("PASS: MULT  (5e1a * 07fe) -> Result: %h", led);
        else 
            $display("FAIL: MULT  Expected 13cc, Got %h", led);

        sw = 16'h0004;
        {btnl, btnr, btnd} = 3'b001; 
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'h3cc0) 
            $display("PASS: SLL   (13cc << 4) -> Result: %h", led);
        else 
            $display("FAIL: SLL   Expected 3cc0, Got %h", led);

        sw = 16'hfa65;
        {btnl, btnr, btnd} = 3'b110;
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'hc7bf) 
            $display("PASS: NAND  ~(3cc0 & fa65) -> Result: %h", led);
        else 
            $display("FAIL: NAND  Expected c7bf, Got %h", led);

        sw = 16'hb2e4;
        {btnl, btnr, btnd} = 3'b011; 
        #10;
        btnc = 1;
        #10;
        btnc = 0;
        #10;

        if (led === 16'h14db) 
            $display("PASS: SUB   (c7bf - b2e4) -> Result: %h", led);
        else 
            $display("FAIL: SUB   Expected 14db, Got %h", led);

        $display("Test Completed.");
        
    end

endmodule
