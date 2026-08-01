//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 5)
// File Name     : control_unit.v
// Module Name   : control_unit
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : Multi-cycle Control Unit Finite State Machine (FSM).
//                 Coordinates the 4-phase execution flow:
//                 Fetch -> Decode -> Execute -> Writeback.
// Target Tools  : Compatible with Icarus Verilog, ModelSim/Questa,
//                 Xilinx Vivado, Intel Quartus Prime, Yosys,
//                 and ASIC synthesis tools.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module control_unit (
    input  wire       clk,          // System Clock Signal
    input  wire       reset,        // Asynchronous Active-High System Reset
    input  wire [7:0] instruction,  // 8-bit Instruction from Instruction Register

    output reg  [2:0] alu_opcode,   // 3-bit ALU Operation Code
    output reg        we,           // Register File Write Enable (Active high in Writeback)
    output reg        ir_load,      // Instruction Register Load Enable (Active high in Fetch)
    output reg        pc_load,      // Program Counter Hold/Load Enable (Low in Writeback to step PC)

    output reg  [1:0] read_addr1,   // Destination Register Address (Operand A)
    output reg  [1:0] read_addr2,   // Source Register Address (Operand B)
    output reg  [1:0] write_addr    // Destination Register Writeback Address
);

    //-------------------------------------------------------------------------
    // Opcode Definitions
    //-------------------------------------------------------------------------
    localparam OP_ADD = 3'b000;
    localparam OP_SUB = 3'b001;
    localparam OP_AND = 3'b010;
    localparam OP_OR  = 3'b011;
    localparam OP_XOR = 3'b100;
    localparam OP_NOT = 3'b101;
    localparam OP_MOV = 3'b110;
    localparam OP_NOP = 3'b111;

    //-------------------------------------------------------------------------
    // Multi-Cycle FSM State Encoding
    //-------------------------------------------------------------------------
    localparam S_FETCH     = 2'b00; // Phase 1: Fetch instruction from ROM to IR
    localparam S_DECODE    = 2'b01; // Phase 2: Decode instruction fields & read RF
    localparam S_EXECUTE   = 2'b10; // Phase 3: ALU Execution
    localparam S_WRITEBACK = 2'b11; // Phase 4: Write result to RF & step PC

    reg [1:0] state, next_state;

    //-------------------------------------------------------------------------
    // Sequential State Register
    //-------------------------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S_FETCH;
        end else begin
            state <= next_state;
        end
    end

    //-------------------------------------------------------------------------
    // Combinational Next-State and Output Logic
    //-------------------------------------------------------------------------
    always @(*) begin
        // Defensive Default Assignments
        next_state = S_FETCH;
        alu_opcode = OP_NOP;
        we         = 1'b0;
        ir_load    = 1'b0;
        pc_load    = 1'b1; // Default: Hold PC constant

        read_addr1 = instruction[2:1]; // Destination Register Rd
        read_addr2 = instruction[4:3]; // Source Register Rs
        write_addr = instruction[2:1]; // Destination Register Rd

        case (state)
            S_FETCH: begin
                ir_load    = 1'b1; // Enable IR capture from ROM
                pc_load    = 1'b1; // Hold PC address constant during fetch
                we         = 1'b0;
                next_state = S_DECODE;
            end

            S_DECODE: begin
                ir_load    = 1'b0; // Freeze IR contents
                pc_load    = 1'b1; // Hold PC address constant
                we         = 1'b0;
                next_state = S_EXECUTE;
            end

            S_EXECUTE: begin
                ir_load    = 1'b0;
                pc_load    = 1'b1;
                we         = 1'b0;
                alu_opcode = instruction[7:5]; // Send opcode to ALU
                next_state = S_WRITEBACK;
            end

            S_WRITEBACK: begin
                ir_load    = 1'b0;
                alu_opcode = instruction[7:5];

                // Deassert pc_load to allow PC to increment naturally (+1) on clock edge
                pc_load    = 1'b0;

                // Assert Register File write enable ONLY if opcode is not NOP
                if (instruction[7:5] != OP_NOP) begin
                    we = 1'b1;
                end else begin
                    we = 1'b0;
                end

                next_state = S_FETCH;
            end

            default: begin
                next_state = S_FETCH;
                ir_load    = 1'b0;
                pc_load    = 1'b1;
                we         = 1'b0;
            end
        endcase
    end

endmodule

`default_nettype wire