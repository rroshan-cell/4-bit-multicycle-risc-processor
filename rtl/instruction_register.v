//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 4)
// File Name     : instruction_register.v
// Module Name   : instruction_register
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : 8-bit Instruction Register (IR) with asynchronous active-high
//                 reset and synchronous load enable (ir_load). Stores the currently
//                 fetched 8-bit instruction for downstream decoding.
// Target Tools  : Compatible with Icarus Verilog, ModelSim/Questa,
//                 Xilinx Vivado, Intel Quartus Prime, Yosys, and ASIC EDA tools.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module instruction_register (
    input  wire       clk,            // System Clock Signal
    input  wire       reset,          // Asynchronous Active-High System Reset
    input  wire       ir_load,        // Synchronous Instruction Load Enable Signal
    input  wire [7:0] instruction_in, // 8-bit Instruction Input from Program Memory
    output reg  [7:0] instruction     // 8-bit Stored Instruction Output
);

    //-------------------------------------------------------------------------
    // Sequential Instruction Register State Block
    // - Asynchronous Reset: Clears IR to 8'h00 upon reset assertion.
    // - Synchronous Load: Captures instruction_in when ir_load is asserted.
    // - Hold State: Retains previous instruction when ir_load is low.
    // - Non-blocking assignments (<=) used exclusively for flip-flop inferencing.
    //-------------------------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            instruction <= 8'h00;
        end else if (ir_load) begin
            instruction <= instruction_in;
        end
    end

endmodule

`default_nettype wire
