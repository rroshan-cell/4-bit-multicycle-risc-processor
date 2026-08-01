//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 6)
// File Name     : program_memory.v
// Module Name   : program_memory
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : 16x8-bit Instruction ROM. Supplies instructions to the
//                 processor based on the Program Counter (PC).
//                 Memory contents are initialized during simulation.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module program_memory (
    input  wire [3:0] address,      // Program Counter Address
    output reg  [7:0] instruction   // Instruction Output
);

    //---------------------------------------------------------------------
    // 16 x 8-bit ROM
    //---------------------------------------------------------------------
    reg [7:0] rom [0:15];

    //---------------------------------------------------------------------
    // Program Initialization
    //---------------------------------------------------------------------
    initial begin

        // Sample demonstration program

        rom[0]  = 8'b110_00_01_0;   // MOV R1,R0
        rom[1]  = 8'b000_01_10_0;   // ADD R2,R1
        rom[2]  = 8'b100_10_11_0;   // XOR R3,R2
        rom[3]  = 8'b101_11_00_0;   // NOT R0,R3
        rom[4]  = 8'b011_00_10_0;   // OR  R2,R0
        rom[5]  = 8'b010_10_01_0;   // AND R1,R2
        rom[6]  = 8'b001_01_11_0;   // SUB R3,R1
        rom[7]  = 8'b111_00_00_0;   // NOP

        rom[8]  = 8'h00;
        rom[9]  = 8'h00;
        rom[10] = 8'h00;
        rom[11] = 8'h00;
        rom[12] = 8'h00;
        rom[13] = 8'h00;
        rom[14] = 8'h00;
        rom[15] = 8'h00;

    end

    //---------------------------------------------------------------------
    // Asynchronous Instruction Read
    //---------------------------------------------------------------------
    always @(*) begin
        instruction = rom[address];
    end

endmodule

`default_nettype wire