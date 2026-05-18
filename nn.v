module nn (
    input [31:0] input_1,
    input [31:0] input_2,
    input clk,
    input resetn,
    input enable,
    output reg [31:0] final_output,
    output reg total_ovf,
    output reg total_zero,
    output reg [2:0] ovf_fsm_stage,
    output reg [2:0] zero_fsm_stage
);

    // --- State Encoding ---
    parameter [2:0] ST_DEACTIVATED  = 3'd0;
    parameter [2:0] ST_LOADING      = 3'd1;
    parameter [2:0] ST_PRE_PROC     = 3'd2;
    parameter [2:0] ST_INPUT_LAYER  = 3'd3;
    parameter [2:0] ST_OUTPUT_LAYER = 3'd4;
    parameter [2:0] ST_POST_PROC    = 3'd5;
    parameter [2:0] ST_IDLE         = 3'd6;
    
    // Overflow Value: -1 
    parameter [31:0] OVF_RESULT_VAL = 32'hFFFFFFFF;
    
    // ALU Operation Codes
    localparam ALUOP_SRA = 4'b0010; // Arithmetic Shift Right
    localparam ALUOP_SLA = 4'b0011; // Arithmetic Shift Left

    reg [2:0] current_state;

    // Intermediate Registers 
    reg [31:0] inter_1, inter_2, inter_3, inter_4, inter_5;
    
    // Loading Counter 
    reg [3:0] load_counter; 
    
    //  Internal Signals for RegFile 
    reg reg_write_en;
    reg [3:0] reg_wr_addr1, reg_wr_addr2;
    reg [31:0] reg_wr_data1, reg_wr_data2;
    wire [31:0] reg_rd_data1, reg_rd_data2, reg_rd_data3, reg_rd_data4;
    reg [3:0] reg_rd_addr1, reg_rd_addr2, reg_rd_addr3, reg_rd_addr4;

    // Signals for ROM 
    reg [7:0] rom_addr1, rom_addr2;
    wire [31:0] rom_dout1, rom_dout2;

    //  Instantiations 
    
    // 1. ROM Instance
    WEIGHT_BIAS_MEMORY #(.DATAWIDTH(32)) rom_inst (
        .clk(clk),
        .addr1(rom_addr1),
        .addr2(rom_addr2),
        .dout1(rom_dout1),
        .dout2(rom_dout2)
    );

    // 2. Register File
    regfile #(.DATAWIDTH(32)) my_regfile (
        .clk(clk),
        .resetn(resetn),
        .write(reg_write_en),
        .readReg1(reg_rd_addr1), .readReg2(reg_rd_addr2), 
        .readReg3(reg_rd_addr3), .readReg4(reg_rd_addr4),
        .writeReg1(reg_wr_addr1), .writeReg2(reg_wr_addr2),
        .writeData1(reg_wr_data1), .writeData2(reg_wr_data2),
        .readData1(reg_rd_data1), .readData2(reg_rd_data2),
        .readData3(reg_rd_data3), .readData4(reg_rd_data4)
    );

    //  ALU & MAC Signals 
    reg [31:0] alu1_op1, alu1_op2;
    reg [3:0]  alu1_op_code;
    wire [31:0] alu1_res;
    wire alu1_zero, alu1_ovf;

    reg [31:0] alu2_op1, alu2_op2;
    reg [3:0]  alu2_op_code;
    wire [31:0] alu2_res;
    wire alu2_zero, alu2_ovf;

    reg [31:0] mac1_op1, mac1_op2, mac1_op3;
    wire [31:0] mac1_res;
    wire mac1_z_m, mac1_z_a, mac1_o_m, mac1_o_a;

    reg [31:0] mac2_op1, mac2_op2, mac2_op3;
    wire [31:0] mac2_res;
    wire mac2_z_m, mac2_z_a, mac2_o_m, mac2_o_a;

    // 3. ALUs
    alu alu_1 (
        .op1(alu1_op1), .op2(alu1_op2), .alu_op(alu1_op_code),
        .result(alu1_res), .zero(alu1_zero), .ovf(alu1_ovf)
    );

    alu alu_2 (
        .op1(alu2_op1), .op2(alu2_op2), .alu_op(alu2_op_code),
        .result(alu2_res), .zero(alu2_zero), .ovf(alu2_ovf)
    );

    // 4. MAC Units
    mac_unit mac_1 (
        .op1(mac1_op1), .op2(mac1_op2), .op3(mac1_op3),
        .total_result(mac1_res),
        .zero_mul(mac1_z_m), .zero_add(mac1_z_a),
        .ovf_mul(mac1_o_m), .ovf_add(mac1_o_a)
    );

    mac_unit mac_2 (
        .op1(mac2_op1), .op2(mac2_op2), .op3(mac2_op3),
        .total_result(mac2_res),
        .zero_mul(mac2_z_m), .zero_add(mac2_z_a),
        .ovf_mul(mac2_o_m), .ovf_add(mac2_o_a)
    );

    //  Combinational Logic: Muxing & Flag Checks 
    reg stage_ovf;
    reg stage_zero;

    always @* begin
        // Default Values
        stage_ovf = 0;
        stage_zero = 0;
        
        alu1_op1 = 0; alu1_op2 = 0; alu1_op_code = 4'b0000;
        alu2_op1 = 0; alu2_op2 = 0; alu2_op_code = 4'b0000;
        
        mac1_op1 = 0; mac1_op2 = 0; mac1_op3 = 0;
        mac2_op1 = 0; mac2_op2 = 0; mac2_op3 = 0;
        
        reg_rd_addr1 = 0; reg_rd_addr2 = 0; reg_rd_addr3 = 0; reg_rd_addr4 = 0;

        case (current_state)
            ST_PRE_PROC: begin
                // Read shift_bias_1 (Reg 2) and shift_bias_2 (Reg 3)
                reg_rd_addr1 = 4'h2; 
                reg_rd_addr2 = 4'h3;
                
                // ALU 1: input_1 >>> shift_bias_1
                alu1_op1 = input_1;
                alu1_op2 = reg_rd_data1; 
                alu1_op_code = ALUOP_SRA; 

                // ALU 2: input_2 >>> shift_bias_2
                alu2_op1 = input_2;
                alu2_op2 = reg_rd_data2;
                alu2_op_code = ALUOP_SRA;

                stage_ovf  = alu1_ovf | alu2_ovf;
                stage_zero = alu1_zero | alu2_zero; 
            end

            ST_INPUT_LAYER: begin
                // Read w1(Reg 4), b1(Reg 5), w2(Reg 6), b2(Reg 7)
                reg_rd_addr1 = 4'h4; 
                reg_rd_addr2 = 4'h5; 
                reg_rd_addr3 = 4'h6; 
                reg_rd_addr4 = 4'h7; 
                
                // MAC 1: inter_1 * w1 + b1
                mac1_op1 = inter_1;
                mac1_op2 = reg_rd_data1; 
                mac1_op3 = reg_rd_data2; 
                
                // MAC 2: inter_2 * w2 + b2
                mac2_op1 = inter_2;
                mac2_op2 = reg_rd_data3; 
                mac2_op3 = reg_rd_data4; 
                
                stage_ovf  = mac1_o_m | mac1_o_a | mac2_o_m | mac2_o_a;
                stage_zero = (mac1_res == 0) | (mac2_res == 0); 
            end

            ST_OUTPUT_LAYER: begin
                // Read w3(Reg 8), w4(Reg 9), b3(Mapped Reg 0)
                reg_rd_addr1 = 4'h8; 
                reg_rd_addr2 = 4'h9; 
                reg_rd_addr3 = 4'h0; 
                
                // Serial Calculation: inter_5 = (inter_3*w3) + (inter_4*w4) + b3
                // MAC 1: tmp = inter_3 * w3 + b3
                mac1_op1 = inter_3;
                mac1_op2 = reg_rd_data1; // w3
                mac1_op3 = reg_rd_data3; // b3
                
                // MAC 2: inter_5 = inter_4 * w4 + tmp
                mac2_op1 = inter_4;
                mac2_op2 = reg_rd_data2; // w4
                mac2_op3 = mac1_res;     // Chaining
                
                stage_ovf  = mac1_o_m | mac1_o_a | mac2_o_m | mac2_o_a;
                stage_zero = (mac2_res == 0);
            end

            ST_POST_PROC: begin
                // Read shift_bias_3 (Mapped Reg 1)
                reg_rd_addr1 = 4'h1; 
                
                // ALU 1: inter_5 <<< shift_bias_3
                alu1_op1 = inter_5;
                alu1_op2 = reg_rd_data1;
                alu1_op_code = ALUOP_SLA; 
                
                stage_ovf  = alu1_ovf;
                stage_zero = alu1_zero;
            end
            
            default: begin
                stage_ovf = 0;
                stage_zero = 0;
            end
        endcase
    end

    // --- Loading Logic (ROM to RegFile) ---
    // Update logic to match rom_bytes.data and nn_model addressing.
    // First data (shift_bias_1) is at Byte 8.
    //  start counter at 1.
    // Cnt 1: Addr = 8, 12.
    // Cnt 2: Write Reg 2,3 (shift_bias1, shift_bias2). Addr = 16, 20.
    // ...
    always @* begin
        reg_write_en = 0;
        reg_wr_addr1 = 0; reg_wr_data1 = 0;
        reg_wr_addr2 = 0; reg_wr_data2 = 0;
        rom_addr1 = 0; rom_addr2 = 0;

        if (current_state == ST_LOADING) begin
            // Address logic: Start reading at Byte 8.
            // (load_counter * 8) ensures step of 8 bytes (2 words).
            // At Cnt=1, Addr1=8, Addr2=12.
            rom_addr1 = (load_counter * 8); 
            rom_addr2 = (load_counter * 8) + 4;

            if (load_counter >= 2) begin
                reg_write_en = 1;
                reg_wr_data1 = rom_dout1;
                reg_wr_data2 = rom_dout2;
                
                // Write logic is delayed by 1 cycle 
                // So when Cnt=2, we write data requested at Cnt=1 (Addr 8,12) -> Reg 2,3
                case (load_counter)
                    4'd2: begin reg_wr_addr1 = 4'h2; reg_wr_addr2 = 4'h3; end // shift_bias1, shift_bias2
                    4'd3: begin reg_wr_addr1 = 4'h4; reg_wr_addr2 = 4'h5; end // w1, b1
                    4'd4: begin reg_wr_addr1 = 4'h6; reg_wr_addr2 = 4'h7; end // w2, b2
                    4'd5: begin reg_wr_addr1 = 4'h8; reg_wr_addr2 = 4'h9; end // w3, w4
                    4'd6: begin reg_wr_addr1 = 4'h0; reg_wr_addr2 = 4'h1; end // b3, shift_bias3 (Mapped to 0,1)
                    default: reg_write_en = 0;
                endcase
            end
        end
    end

    //  FSM Sequential Logic 
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            current_state <= ST_DEACTIVATED;
            inter_1 <= 0; inter_2 <= 0; inter_3 <= 0; inter_4 <= 0; inter_5 <= 0;
            final_output <= 0;
            load_counter <= 1; // Start counter at 1 to align with address 8
            total_ovf <= 0;
            total_zero <= 0;
            ovf_fsm_stage <= 3'b111;
            zero_fsm_stage <= 3'b111;
        end else begin
            // Global Overflow Check
            if (stage_ovf && (current_state >= ST_PRE_PROC && current_state <= ST_POST_PROC)) begin
                current_state <= ST_IDLE;
                final_output <= OVF_RESULT_VAL; // Set to -1
                total_ovf <= 1;
                ovf_fsm_stage <= current_state; 
            end 
            else begin
                case (current_state)
                    ST_DEACTIVATED: begin
                        load_counter <= 1;
                        // Start only if enable is HIGH
                        if (enable) current_state <= ST_LOADING;
                    end

                    ST_LOADING: begin

                        if (load_counter < 7) 
                            load_counter <= load_counter + 1;
                        else 
                            current_state <= ST_PRE_PROC; // Proceed to execution
                    end

                    ST_PRE_PROC: begin
                        inter_1 <= alu1_res;
                        inter_2 <= alu2_res;
                        if (stage_zero) begin 
                            total_zero <= 1; 
                            zero_fsm_stage <= ST_PRE_PROC; 
                        end
                        current_state <= ST_INPUT_LAYER;
                    end

                    ST_INPUT_LAYER: begin
                        inter_3 <= mac1_res;
                        inter_4 <= mac2_res;
                        if (stage_zero) begin 
                            total_zero <= 1; 
                            zero_fsm_stage <= ST_INPUT_LAYER; 
                        end
                        current_state <= ST_OUTPUT_LAYER;
                    end

                    ST_OUTPUT_LAYER: begin
                        inter_5 <= mac2_res; 
                        if (stage_zero) begin 
                            total_zero <= 1; 
                            zero_fsm_stage <= ST_OUTPUT_LAYER; 
                        end
                        current_state <= ST_POST_PROC;
                    end

                    ST_POST_PROC: begin
                        final_output <= alu1_res;
                        if (stage_zero) begin 
                            total_zero <= 1; 
                            zero_fsm_stage <= ST_POST_PROC; 
                        end
                        current_state <= ST_IDLE;
                    end

                    ST_IDLE: begin
                        if (enable) begin
                            // Reset flags for new run
                            total_ovf <= 0;
                            total_zero <= 0;
                            ovf_fsm_stage <= 3'b111;
                            zero_fsm_stage <= 3'b111;
                            current_state <= ST_PRE_PROC;
                        end
                    end
                endcase
            end
        end
    end

endmodule