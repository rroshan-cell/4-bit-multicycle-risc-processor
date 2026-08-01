//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 2)
// File Name     : register_file.v
// Module Name   : register_file
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : 4x4-bit Register File containing 4 general-purpose registers
//                 (R0-R3). Features asynchronous active-high reset to prevent X
//                 propagation, 1 synchronous write port, and 2 asynchronous
//                 combinational read ports.
// Target Tools  : Compatible with Icarus Verilog, ModelSim/Questa,
//                 Xilinx Vivado, Intel Quartus Prime, Yosys, and ASIC EDA tools.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module register_file (
    input  wire       clk,        // System Clock Input
    input  wire       reset,      // Asynchronous Active-High System Reset
    input  wire       we,         // Write Enable (Active High)
    input  wire [1:0] write_addr, // 2-bit Destination Register Address (R0-R3)
    input  wire [3:0] write_data, // 4-bit Data to Write
    input  wire [1:0] read_addr1, // 2-bit Read Address 1 (Source Operand A)
    input  wire [1:0] read_addr2, // 2-bit Read Address 2 (Source Operand B)
    output reg  [3:0] read_data1, // 4-bit Output Data 1 (Source Operand A)
    output reg  [3:0] read_data2  // 4-bit Output Data 2 (Source Operand B)
);

    //-------------------------------------------------------------------------
    // Internal Memory Array: 4 Registers, each 4 bits wide (R0 to R3)
    //-------------------------------------------------------------------------
    reg [3:0] registers [0:3];

    //-------------------------------------------------------------------------
    // Synchronous Write Logic with Asynchronous Reset (Port 0)
    // - Asynchronous active-high reset clears all registers (R0-R3) to 4'b0000.
    // - Non-blocking assignments (<=) used for sequential logic.
    // - Writes target register on posedge clk when WE is asserted.
    //-------------------------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            registers[0] <= 4'b0000;
            registers[1] <= 4'b0000;
            registers[2] <= 4'b0000;
            registers[3] <= 4'b0000;
        end else if (we) begin
            registers[write_addr] <= write_data;
        end
    end

    //-------------------------------------------------------------------------
    // Asynchronous Combinational Read Logic - Port 1 (Operand A)
    //-------------------------------------------------------------------------
    always @(*) begin
        read_data1 = 4'b0000; // Pre-case default initialization
        case (read_addr1)
            2'b00:   read_data1 = registers[0];
            2'b01:   read_data1 = registers[1];
            2'b10:   read_data1 = registers[2];
            2'b11:   read_data1 = registers[3];
            default: read_data1 = 4'b0000;
        endcase
    end

    //-------------------------------------------------------------------------
    // Asynchronous Combinational Read Logic - Port 2 (Operand B)
    //-------------------------------------------------------------------------
    always @(*) begin
        read_data2 = 4'b0000; // Pre-case default initialization
        case (read_addr2)
            2'b00:   read_data2 = registers[0];
            2'b01:   read_data2 = registers[1];
            2'b10:   read_data2 = registers[2];
            2'b11:   read_data2 = registers[3];
            default: read_data2 = 4'b0000;
        endcase
    end

endmodule

`default_nettype wire
