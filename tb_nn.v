`timescale 1ns / 1ps

module tb_nn;

 
    `include "nn_model.v"

    // Inputs
    reg clk;
    reg resetn;
    reg enable;
    reg signed [31:0] input_1;
    reg signed [31:0] input_2;

    // Outputs
    wire signed [31:0] final_output;
    wire total_ovf;
    wire total_zero;
    wire [2:0] ovf_fsm_stage;
    wire [2:0] zero_fsm_stage;

    // Simulation Variables
    integer i;
    integer pass_count;
    integer total_tests;
    reg signed [31:0] expected_out;
    
    // Limits
    localparam signed [31:0] MAX_POS = 32'h7FFFFFFF;
    localparam signed [31:0] MAX_NEG = 32'h80000000;

    // Instantiate the Unit Under Test (UUT)
    nn uut (
        .input_1(input_1), 
        .input_2(input_2), 
        .clk(clk), 
        .resetn(resetn), 
        .enable(enable), 
        .final_output(final_output), 
        .total_ovf(total_ovf), 
        .total_zero(total_zero), 
        .ovf_fsm_stage(ovf_fsm_stage), 
        .zero_fsm_stage(zero_fsm_stage)
    );

    // Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test Procedure
    initial begin
        // Initialize Inputs
        input_1 = 0;
        input_2 = 0;
        resetn = 0; // Active low reset
        enable = 0;
        pass_count = 0;
        total_tests = 0;

        // Reset Sequence
        #100;
        resetn = 1; // Release Reset 
        #10;
        enable = 1; // Start System
        
        $display("Starting System... Loading Weights...");
        
        // Wait for Loading to finish 
        #200; 
        
        // Start Testing Loop 
        for (i = 0; i < 100; i = i + 1) begin
            total_tests = total_tests + 1;
            
            // 1. Generate Inputs
            if (i < 34) begin
                // Random Range [-4096, 4095]
                input_1 = $urandom_range(0, 8191) - 4096;
                input_2 = $urandom_range(0, 8191) - 4096;
            end else if (i < 67) begin
                // Large Positive for Overflow Check
                input_1 = $urandom_range(MAX_POS/2, MAX_POS);
                input_2 = $urandom_range(MAX_POS/2, MAX_POS);
            end else begin
                // Large Negative for Overflow Check
                input_1 = $urandom_range(MAX_NEG, MAX_NEG/2); 
                input_2 = $urandom_range(MAX_NEG, MAX_NEG/2);
            end

            // Wait for processing 
            #100; 

            // Calculate Expected Result using the provided Golden Model
            expected_out = nn_model(input_1, input_2);

            // Compare Results
            if (final_output !== expected_out) begin
                $display("ERROR at time %t (Test %0d)", $time, i);
                $display("Inputs: %d, %d", input_1, input_2);
                $display("DUT Output: %h", final_output);
                $display("Ref Output: %h", expected_out);
                $display("Total Overflow: %b", total_ovf);
            end else begin
                pass_count = pass_count + 1;
            end
            
            // Wait before next input
            #10;
        end

        // Final Report
        $display("------------------------------------------------");
        $display("Tests Completed: %d / %d PASS", pass_count, total_tests);
        $display("------------------------------------------------");
       
    end
      
endmodule