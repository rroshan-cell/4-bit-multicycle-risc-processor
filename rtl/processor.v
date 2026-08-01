//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 7 - Top Level)
// File Name     : processor.v
// Module Name   : processor
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : Top-level multi-cycle processor integrating Program Counter,
//                 Program Memory, Instruction Register, Control Unit FSM,
//                 Register File, and Arithmetic Logic Unit.
// Target Tools  : Compatible with Icarus Verilog, ModelSim/Questa,
//                 Xilinx Vivado, Intel Quartus Prime, Yosys,
//                 and ASIC synthesis tools.
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module processor (
    input wire clk,   // Global Clock Input
    input wire reset  // Global Asynchronous Active-High Reset
);

    //-------------------------------------------------------------------------
    // Internal Datapath Interconnect Wires
    //-------------------------------------------------------------------------
    wire [3:0] pc;              // Current Program Counter Address
    wire       pc_load;         // PC Hold/Load Control Signal
    wire [3:0] pc_in;           // Target Load Address for PC (Connected to pc for holding)

    wire [7:0] instruction_bus; // Raw 8-bit Instruction from Program ROM
    wire [7:0] instruction;     // Latched 8-bit Instruction from IR
    wire       ir_load;         // Instruction Register Load Enable

    wire [2:0] alu_opcode;      // 3-bit Decoded ALU Operation Code
    wire       we;              // Register File Write Enable

    wire [1:0] rs_addr;         // Source Register Address (Rs)
    wire [1:0] rd_addr;         // Destination Register Address (Rd)
    wire [1:0] write_addr;      // Destination Register Writeback Address

    wire [3:0] operand_A;       // Operand A from RF (read_data1)
    wire [3:0] operand_B;       // Operand B from RF (read_data2)
    wire [3:0] alu_result;      // Execution Result from ALU

    // Pass current PC back into pc_in so that when pc_load = 1, PC holds value.
    assign pc_in = pc;

    //-------------------------------------------------------------------------
    // 1. Program Counter (Module 3)
    //-------------------------------------------------------------------------
    program_counter PC (
        .clk(clk),
        .reset(reset),
        .pc_load(pc_load),
        .pc_in(pc_in),
        .pc(pc)
    );

    //-------------------------------------------------------------------------
    // 2. Program Memory / ROM (Module 6)
    //-------------------------------------------------------------------------
    program_memory ROM (
        .address(pc),
        .instruction(instruction_bus)
    );

    //-------------------------------------------------------------------------
    // 3. Instruction Register (Module 4)
    //-------------------------------------------------------------------------
    instruction_register IR (
        .clk(clk),
        .reset(reset),
        .ir_load(ir_load),
        .instruction_in(instruction_bus),
        .instruction(instruction)
    );

    //-------------------------------------------------------------------------
    // 4. Multi-Cycle Control Unit FSM (Module 5)
    //-------------------------------------------------------------------------
    control_unit CU (
        .clk(clk),
        .reset(reset),
        .instruction(instruction),
        .alu_opcode(alu_opcode),
        .we(we),
        .ir_load(ir_load),
        .pc_load(pc_load),
        .read_addr1(rd_addr),
        .read_addr2(rs_addr),
        .write_addr(write_addr)
    );

    //-------------------------------------------------------------------------
    // 5. Register File (Module 2)
    //-------------------------------------------------------------------------
    register_file RF (
        .clk(clk),
        .reset(reset),
        .we(we),
        .write_addr(write_addr),
        .write_data(alu_result),
        .read_addr1(rd_addr),
        .read_addr2(rs_addr),
        .read_data1(operand_A),
        .read_data2(operand_B)
    );

    //-------------------------------------------------------------------------
    // 6. Arithmetic Logic Unit (Module 1)
    //-------------------------------------------------------------------------
    alu ALU (
        .A(operand_A),
        .B(operand_B),
        .opcode(alu_opcode),
        .result(alu_result)
    );

endmodule

`default_nettype wire