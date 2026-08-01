//=============================================================================
// File Name   : alu.v
// Module Name : alu
// Project     : 4-bit Processor (Module 1 - Arithmetic Logic Unit)
// Standard    : IEEE 1364-2001 Verilog HDL
// Description : Pure combinational 4-bit ALU executing arithmetic, logic,
//               and data transfer operations controlled by a 3-bit opcode.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module alu (
    input  wire [3:0] A,        // 4-bit Operand Input A
    input  wire [3:0] B,        // 4-bit Operand Input B
    input  wire [2:0] opcode,   // 3-bit Operation Code
    output reg  [3:0] result    // 4-bit ALU Execution Result
);

    //-------------------------------------------------------------------------
    // Opcode Local Parameters (IEEE 1364-2001 compliant constants)
    //-------------------------------------------------------------------------
    localparam OP_ADD = 3'b000; // Addition: Result = A + B
    localparam OP_SUB = 3'b001; // Subtraction: Result = A - B
    localparam OP_AND = 3'b010; // Bitwise AND: Result = A & B
    localparam OP_OR  = 3'b011; // Bitwise OR: Result = A | B
    localparam OP_XOR = 3'b100; // Bitwise XOR: Result = A ^ B
    localparam OP_NOT = 3'b101; // Bitwise NOT: Result = ~A
    localparam OP_MOV = 3'b110; // Move B: Result = B
    localparam OP_NOP = 3'b111; // No Operation: Result = A

    //-------------------------------------------------------------------------
    // Combinational ALU Process Block
    //-------------------------------------------------------------------------
    always @(*) begin
        // Default assignment ensures result is driven on all paths,
        // eliminating any risk of transparent latch inference.
        result = 4'b0000;

        case (opcode)
            OP_ADD:  result = A + B;
            OP_SUB:  result = A - B;
            OP_AND:  result = A & B;
            OP_OR:   result = A | B;
            OP_XOR:  result = A ^ B;
            OP_NOT:  result = ~A;
            OP_MOV:  result = B;
            OP_NOP:  result = A;
            default: result = 4'b0000;
        endcase
    end

endmodule

`default_nettype wire
