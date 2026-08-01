//=============================================================================
// Project       : Industry-Grade 4-bit Processor (Module 10 - Self-Checking Testbench)
// File Name     : processor_tb.v
// Module Name   : processor_tb
// Standard      : IEEE 1364-2001 Verilog HDL
// Description   : Production-Grade Self-Checking Verification Testbench.
//                 Provides deterministic clock/reset generation, real-time event
//                 monitoring, step-by-step instruction execution checks, and
//                 automatic PASS/FAIL assertion framework with summary reporting.
// Target Tools  : Icarus Verilog, GTKWave, ModelSim/Questa, Vivado, Quartus, Yosys
//=============================================================================

`timescale 1ns/1ps
`default_nettype none

module processor_tb;

    //-------------------------------------------------------------------------
    // 1. Testbench Signals & Variables
    //-------------------------------------------------------------------------
    reg clk;
    reg reset;

    // Automated Verification Statistics Counters
    integer total_tests;
    integer pass_count;
    integer fail_count;

    //-------------------------------------------------------------------------
    // 2. Device Under Test (DUT) Instantiation
    //-------------------------------------------------------------------------
    processor DUT (
        .clk(clk),
        .reset(reset)
    );

    //-------------------------------------------------------------------------
    // 3. Clock Generator (100 MHz System Clock -> 10ns Period)
    //-------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    //-------------------------------------------------------------------------
    // 4. Deterministic Reset Generator
    //-------------------------------------------------------------------------
    initial begin
        reset = 1'b1; // Assert active-high asynchronous reset at startup
        #20;          // Hold reset active for 2 full clock cycles (20ns)
        reset = 1'b0; // Release reset cleanly on clock boundary
    end

    //-------------------------------------------------------------------------
    // 5. Waveform Dump Configuration (GTKWave Compatibility)
    //-------------------------------------------------------------------------
    initial begin
        $dumpfile("processor.vcd");
        $dumpvars(0, processor_tb);
        $dumpvars(0, DUT.RF);
    end

    //-------------------------------------------------------------------------
    // 6. FSM State Name Helper Function (IEEE 1364-2001 Compliant)
    //-------------------------------------------------------------------------
    function [71:0] get_state_name;
        input [1:0] state_code;
        begin
            case (state_code)
                2'b00:   get_state_name = "FETCH    ";
                2'b01:   get_state_name = "DECODE   ";
                2'b10:   get_state_name = "EXECUTE  ";
                2'b11:   get_state_name = "WRITEBACK";
                default: get_state_name = "UNKNOWN  ";
            endcase
        end
    endfunction

    //-------------------------------------------------------------------------
    // 7. Automatic Verification Framework Tasks
    //-------------------------------------------------------------------------
    task check_value;
        input [8*40-1:0] test_name; // Test description string (up to 40 chars)
        input [31:0]     expected;  // Expected value
        input [31:0]     actual;    // Actual value from DUT
        begin
            total_tests = total_tests + 1;
            if (expected === actual) begin
                $display("  [PASS] Test %02d: %-32s | Expected: 0x%0h (0b%0b) | Actual: 0x%0h (0b%0b)",
                         total_tests, test_name, expected, expected, actual, actual);
                pass_count = pass_count + 1;
            end else begin
                $display("  [FAIL] Test %02d: %-32s | Expected: 0x%0h | Actual: 0x%0h <*** ERROR ***",
                         total_tests, test_name, expected, actual);
                fail_count = fail_count + 1;
            end
        end
    endtask

    //-------------------------------------------------------------------------
    // 8. Real-Time State & Event Monitoring
    // Prints datapath & control signals on every clock cycle after reset
    //-------------------------------------------------------------------------
    always @(posedge clk) begin
        if (!reset) begin
            $display("[%06t ps] PC: %h | State: %s | IR: 8'h%h | Opcode: %b | WE: %b | WAddr: R%0d | ALU Out: 4'h%h | R0: 4'h%h | R1: 4'h%h | R2: 4'h%h | R3: 4'h%h",
                     $time,
                     DUT.PC.pc,
                     get_state_name(DUT.CU.state),
                     DUT.IR.instruction,
                     DUT.CU.alu_opcode,
                     DUT.CU.we,
                     DUT.CU.write_addr,
                     DUT.ALU.result,
                     DUT.RF.registers[0],
                     DUT.RF.registers[1],
                     DUT.RF.registers[2],
                     DUT.RF.registers[3]);
        end
    end

    //-------------------------------------------------------------------------
    // 9. Directed Self-Checking Test Sequence
    //-------------------------------------------------------------------------
    initial begin
        // Initialize verification counters
        total_tests = 0;
        pass_count  = 0;
        fail_count  = 0;

        // Print Project Verification Banner
        $display("==================================================================");
        $display("   INDUSTRY-GRADE 4-BIT MULTI-CYCLE PROCESSOR VERIFICATION ENVIRONMENT   ");
        $display("==================================================================");
        $display(" Standard      : IEEE 1364-2001 Verilog HDL");
        $display(" System Clock  : 100 MHz (Period: 10 ns)");
        $display(" Reset Type    : Active-High Asynchronous");
        $display(" Architecture  : 4-Stage Multi-Cycle (Fetch->Decode->Exec->WB)");
        $display("==================================================================");
        $display("");

        //---------------------------------------------------------------------
        // Test Suite 1: Post-Reset Initial State Verification
        //---------------------------------------------------------------------
        #15; // Wait while reset is active high
        $display("--- Test Suite 1: Reset State Verification (t = 15 ns) ---");
        check_value("Reset State: R0 Value",          32'h0, DUT.RF.registers[0]);
        check_value("Reset State: R1 Value",          32'h0, DUT.RF.registers[1]);
        check_value("Reset State: R2 Value",          32'h0, DUT.RF.registers[2]);
        check_value("Reset State: R3 Value",          32'h0, DUT.RF.registers[3]);
        check_value("Reset State: Program Counter",   32'h0, DUT.PC.pc);
        check_value("Reset State: Instruction Reg",   32'h0, DUT.IR.instruction);
        check_value("Reset State: FSM State",         32'h0, DUT.CU.state);
        $display("");

        //---------------------------------------------------------------------
        // Test Suite 2: Step-by-Step Instruction Execution Checks
        //---------------------------------------------------------------------
        // Wait for Reset Release at t = 20ns
        #10; // t = 25ns (Posedge 1, S_FETCH of Inst 1)

        // Instruction 1: MOV R1, R0 (WB completes at t = 55ns)
        #31; // t = 56ns
        $display("--- Test Suite 2: Step-by-Step Instruction Verification ---");
        check_value("Inst 1 (MOV R1,R0): R1 Value",   32'h0, DUT.RF.registers[1]);
        check_value("Inst 1 (MOV R1,R0): PC Step",    32'h1, DUT.PC.pc);

        // Instruction 2: ADD R2, R1 (WB completes at t = 95ns)
        #40; // t = 96ns
        check_value("Inst 2 (ADD R2,R1): R2 Value",   32'h0, DUT.RF.registers[2]);
        check_value("Inst 2 (ADD R2,R1): PC Step",    32'h2, DUT.PC.pc);

        // Instruction 3: XOR R3, R2 (WB completes at t = 135ns)
        #40; // t = 136ns
        check_value("Inst 3 (XOR R3,R2): R3 Value",   32'h0, DUT.RF.registers[3]);
        check_value("Inst 3 (XOR R3,R2): PC Step",    32'h3, DUT.PC.pc);

        // Instruction 4: NOT R0, R3 (WB completes at t = 175ns)
        #40; // t = 176ns
        check_value("Inst 4 (NOT R0,R3): R0 Value",   32'hF, DUT.RF.registers[0]);
        check_value("Inst 4 (NOT R0,R3): PC Step",    32'h4, DUT.PC.pc);

        // Instruction 5: OR R2, R0 (WB completes at t = 215ns)
        #40; // t = 216ns
        check_value("Inst 5 (OR  R2,R0): R2 Value",   32'hF, DUT.RF.registers[2]);
        check_value("Inst 5 (OR  R2,R0): PC Step",    32'h5, DUT.PC.pc);

        // Instruction 6: AND R1, R2 (WB completes at t = 255ns)
        #40; // t = 256ns
        check_value("Inst 6 (AND R1,R2): R1 Value",   32'h0, DUT.RF.registers[1]);
        check_value("Inst 6 (AND R1,R2): PC Step",    32'h6, DUT.PC.pc);

        // Instruction 7: SUB R3, R1 (WB completes at t = 295ns)
        #40; // t = 296ns
        check_value("Inst 7 (SUB R3,R1): R3 Value",   32'h0, DUT.RF.registers[3]);
        check_value("Inst 7 (SUB R3,R1): PC Step",    32'h7, DUT.PC.pc);

        // Instruction 8: NOP (WB completes at t = 335ns)
        #40; // t = 336ns
        check_value("Inst 8 (NOP)      : PC Step",    32'h8, DUT.PC.pc);
        $display("");

        //---------------------------------------------------------------------
        // Test Suite 3: Final Processor Architectural State Verification
        //---------------------------------------------------------------------
        #4; // t = 340ns (At completion of demo program execution)
        $display("--- Test Suite 3: Final Architectural State Verification (t = 340 ns) ---");
        check_value("Final State: Register R0",      32'hF, DUT.RF.registers[0]);
        check_value("Final State: Register R1",      32'h0, DUT.RF.registers[1]);
        check_value("Final State: Register R2",      32'hF, DUT.RF.registers[2]);
        check_value("Final State: Register R3",      32'h0, DUT.RF.registers[3]);
        check_value("Final State: Program Counter",   32'h8, DUT.PC.pc);
        check_value("Final State: FSM State",         32'h0, DUT.CU.state);
        $display("");

        //---------------------------------------------------------------------
        // Simulation Summary & Automatic PASS/FAIL Reporting
        //---------------------------------------------------------------------
        $display("====================================================");
        $display("               VERIFICATION SUMMARY                 ");
        $display("====================================================");
        $display("  TOTAL TESTS : %0d", total_tests);
        $display("  PASSED      : %0d", pass_count);
        $display("  FAILED      : %0d", fail_count);
        $display("====================================================");
        $display("");

        if (fail_count == 0) begin
            $display("******** ALL TESTS PASSED ********");
        end else begin
            $display("******** TEST FAILED ********");
        end
        $display("");

        $finish;
    end

endmodule

`default_nettype wire