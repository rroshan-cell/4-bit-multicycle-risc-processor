//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 3)
// File Name     : program_counter.v
// Module Name   : program_counter
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : 4-bit Program Counter (PC) register featuring asynchronous
//                 active-high reset, synchronous load for branches/jumps,
//                 and automatic sequential instruction address incrementing.
// Target Tools  : Compatible with Icarus Verilog, ModelSim/Questa,
//                 Xilinx Vivado, Intel Quartus Prime, Yosys, and ASIC EDA tools.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module program_counter (
    input  wire       clk,      // System Clock Signal
    input  wire       reset,    // Asynchronous Active-High System Reset
    input  wire       pc_load,  // Synchronous PC Load Enable (Jump/Branch Control)
    input  wire [3:0] pc_in,    // 4-bit Target Jump/Branch Address
    output reg  [3:0] pc        // 4-bit Current Program Counter Output Value
);

    //-------------------------------------------------------------------------
    // Sequential Program Counter State Register
    // - Asynchronous Reset: Forces PC to 4'b0000 upon reset assertion.
    // - Synchronous Load: Loads target address (pc_in) when pc_load is asserted.
    // - Automatic Increment: Increments PC by 1 on every active clock edge.
    // - Non-blocking assignments (<=) used exclusively for flip-flop inferencing.
    //-------------------------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc <= 4'b0000;
        end else if (pc_load) begin
            pc <= pc_in;
        end else begin
            pc <= pc + 4'd1;
        end
    end

endmodule

`default_nettype wire
