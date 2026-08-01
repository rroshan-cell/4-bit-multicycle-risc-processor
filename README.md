# Industry-Grade 4-Bit Multi-Cycle RISC Processor

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Verilog Standard](https://img.shields.io/badge/Standard-IEEE%201364--2001-blue.svg)](rtl/)
[![Verification Status](https://img.shields.io/badge/Assertions-28%2F28%20Passed-brightgreen.svg)](tb/processor_tb.v)
[![Synthesis Engine](https://img.shields.io/badge/Synthesis-Yosys%200.67%20Passed-orange.svg)](sim/statistics.txt)
[![Target Platform](https://img.shields.io/badge/Target-Digilent%20Basys--3%20%28XC7A35T%29-red.svg)](constraints/processor_template.xdc)

An industry-grade, fully verified **4-Bit Multi-Cycle RISC Processor** designed from scratch in strict compliance with the **IEEE 1364-2001 Verilog HDL** standard. The processor implements a classic Harvard memory architecture driven by a deterministic 4-state Finite State Machine (FSM) control engine.

This repository provides a complete, publication-ready open-source hardware design suitable for semiconductor engineering portfolios, university coursework, FPGA/ASIC synthesis showcases, and digital design demonstrations.

---

## 1. Project Overview

The objective of this project is to demonstrate an end-to-end digital IC design flow—from RTL microarchitecture definition and self-checking testbench verification to Yosys logic synthesis, gate-level netlist auditing, and FPGA implementation constraint planning.

- **Architecture Type**: Harvard RISC Architecture (Separate Instruction ROM & Data Register File).
- **Datapath Width**: 4-bit parallel integer datapath.
- **Execution Model**: Deterministic 4-state multi-cycle execution (`FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WRITEBACK`).
- **Target Performance**: Fixed $4.0\text{ CPI}$ ($0.25\text{ IPC}$).
- **Hardware Footprint**: **381 synthesized cells** and **34 D Flip-Flops** reported by the Yosys technology mapping flow.

---

## 2. Key Features

- **Strict IEEE 1364-2001 Verilog HDL Compliance**: Synthesizable, modular RTL design excluding SystemVerilog constructs for maximum vendor tool portability.
- **Modular Hardware Separation**: Clean physical partitioning into ALU, Register File, Program Counter, Instruction Register, Program Memory, and Control Unit FSM.
- **Self-Checking Testbench Suite**: 28 automated assertion checks covering reset state, multi-cycle state transitions, register writeback accuracy, and final architectural states ($100\%$ pass rate).
- **Dead-Code Preserved Yosys Synthesis**: Fully mapped technology netlist (`sim/processor_synth.v`) with explicit `keep` attributes preventing zero-output Dead Code Elimination (DCE).
- **Automated Vivado Implementation Flow**: Production TCL script (`scripts/vivado_implementation.tcl`) and XDC constraints (`constraints/processor_template.xdc`) targeting the **Digilent Basys-3 FPGA Board** (`xc7a35tcpg236-1`).

---

## 3. Microarchitectural Topology

The processor partitioning separates the **Control Path** (FSM sequencing and enable generation) from the **Datapath** (storage registers, ALU operators, and ROM memory lookup).

```
                      +-----------------------------+
                      |     Program Counter (PC)    |
                      |        4-bit Register       |
                      +-----------------------------+
                                     | Address [3:0]
                                     v
                      +-----------------------------+
                      |    Program Memory (ROM)     |
                      |      16 x 8-bit ROM Array   |
                      +-----------------------------+
                                     | Instruction [7:0]
                                     v
                      +-----------------------------+
                      |  Instruction Register (IR)  |
                      |        8-bit Register       |
                      +-----------------------------+
                                     | Opcode [7:5] / Reg Addrs [4:1]
                                     v
  +-------------------------------------------------------------------+
  |               Control Unit FSM (4-State Engine)                   |
  |      Generates: ir_load, pc_load, we, alu_opcode[2:0]            |
  +-------------------------------------------------------------------+
        |                      |                               |
        | ir_load              | we (Write Enable)             | alu_opcode[2:0]
        v                      v                               v
  +---------------+   +-------------------+          +-----------------+
  | Instruction   |   | Register File (RF)|--Op A--->| Arithmetic      |
  | Register (IR) |   | 4 x 4-bit Regs    |--Op B--->| Logic Unit (ALU)|
  +---------------+   | (R0, R1, R2, R3)  |          | 4-bit Operator  |
                      +-------------------+          +-----------------+
                                ^                            |
                                |===== Writeback Bus ========|
```

---

## 4. Instruction Set Architecture (ISA)

The processor uses a uniform **8-bit fixed-length instruction format**:

```
  8-BIT INSTRUCTION ENCODING FORMAT
  +-------------------+-------------------+-------------------+-----------+
  |   Opcode [7:5]    | Source Reg [4:3]  | Dest Reg [2:1]    | Unused[0] |
  |      3 Bits       |  Rs Address (2B)  |  Rd Address (2B)  |   1 Bit   |
  +-------------------+-------------------+-------------------+-----------+
```

### Supported Instruction Decoding Table

| Opcode [7:5] | Mnemonic | Register Transfer Logic Operation | Execution Cycles |
| :---: | :--- | :--- | :---: |
| `3'b000` | **ADD** | $R_d \leftarrow R_d + R_s$ | 4 Cycles |
| `3'b001` | **SUB** | $R_d \leftarrow R_d - R_s$ | 4 Cycles |
| `3'b010` | **AND** | $R_d \leftarrow R_d \text{ AND } R_s$ | 4 Cycles |
| `3'b011` | **OR**  | $R_d \leftarrow R_d \text{ OR } R_s$  | 4 Cycles |
| `3'b100` | **XOR** | $R_d \leftarrow R_d \text{ XOR } R_s$ | 4 Cycles |
| `3'b101` | **NOT** | $R_d \leftarrow \text{NOT } R_s$      | 4 Cycles |
| `3'b110` | **MOV** | $R_d \leftarrow R_s$                 | 4 Cycles |
| `3'b111` | **NOP** | No Operation ($we = 0$)              | 4 Cycles |

---

## 5. Repository Structure

```text
03_04_bit_Processor/
├── rtl/                        # IEEE 1364-2001 Verilog Source Files
│   ├── alu.v                   # 4-bit Arithmetic Logic Unit
│   ├── register_file.v         # 4x4-bit General-Purpose Register File
│   ├── program_counter.v       # 4-bit Program Counter Register
│   ├── instruction_register.v # 8-bit Instruction Register
│   ├── program_memory.v        # 16x8-bit Combinational ROM Memory
│   ├── control_unit.v          # 4-State Finite State Machine
│   └── processor.v             # Top-Level Structural Processor Wrapper
├── tb/                         # Verification Testbenches
│   └── processor_tb.v          # Self-Checking Testbench (28 Assertions)
├── sim/                        # Simulation & Synthesis Outputs
│   ├── processor_synth.v       # Synthesized Structural Gate Netlist
│   ├── statistics.txt          # Empirical Yosys Primitive Cell Metrics
│   ├── hierarchy.txt           # Yosys Module Hierarchy Tree Log
│   └── synthesis.log           # Yosys Full Synthesis Log
├── constraints/                # FPGA Pin & Timing Constraints
│   └── processor_template.xdc  # Production Xilinx Vivado XDC Constraints
├── scripts/                    # Automation Build Scripts
│   └── vivado_implementation.tcl # Automated Vivado Implementation TCL Script
├── docs/                       # Engineering Module Reports (Modules 11-20)
├── yosys_synth.ys              # Main Production Yosys Synthesis Script
├── .gitignore                  # Git Ignore Settings
├── LICENSE                     # MIT Open Source License
├── CONTRIBUTING.md             # Open Source Contribution Guidelines
├── CODE_OF_CONDUCT.md          # Community Code of Conduct
├── CHANGELOG.md                # Project Version Release Notes
└── RELEASE_CHECKLIST.md        # Pre-Release Quality Audit Sign-Off
```

---

## 6. Hardware Design & Implementation Flow

The processor was developed and verified following standard semiconductor design practices:

```
  HARDWARE DESIGN & VERIFICATION FLOW
  +-----------------------------------------------------------------+
  | 1. Golden IEEE 1364-2001 Verilog RTL (rtl/*.v)                  |
  +-----------------------------------------------------------------+
                                  |
                                  v  Icarus Verilog + GTKWave Simulation
  +-----------------------------------------------------------------+
  | 2. Behavioral Verification (tb/processor_tb.v: 28/28 Passed)     |
  +-----------------------------------------------------------------+
                                  |
                                  v  Yosys 0.67 Technology Mapping
  +-----------------------------------------------------------------+
  | 3. Logic Synthesis & Netlist Audit (381 Cells, 34 DFFs)         |
  +-----------------------------------------------------------------+
                                  |
                                  v  Gate-Level Simulation Setup
  +-----------------------------------------------------------------+
  | 4. Post-Synthesis Netlist Audit (sim/processor_synth.v)         |
  +-----------------------------------------------------------------+
                                  |
                                  v  Vivado Automation TCL & XDC Constraints
  +-----------------------------------------------------------------+
  | 5. FPGA IMPLEMENTATION PLANNING & BRING-UP CHECKLIST            |
  +-----------------------------------------------------------------+
```

---

## 7. RTL Verification Results

Functional verification was performed using Icarus Verilog and GTKWave. The self-checking testbench (`tb/processor_tb.v`) executes an 8-instruction program sequence and validates register writeback, PC increments, and control state transitions against 28 automated assertions.

```text
====================================================
               VERIFICATION SUMMARY                 
====================================================
  TOTAL TESTS EXECUTED : 28
  PASSED ASSERTIONS    : 28
  FAILED ASSERTIONS    : 0
  ASSERTION COVERAGE   : 100.0 %
====================================================
******** ALL TESTS PASSED ********
```

### Verified Test Suites:
- **Test Suite 1 (Reset Verification)**: Validates that `R0–R3`, `PC`, `IR`, and `FSM` initialize cleanly to `0x0` upon assertion of `reset`.
- **Test Suite 2 (Instruction Execution)**: Validates step-by-step register updates across `MOV`, `ADD`, `XOR`, `NOT`, `OR`, `AND`, `SUB`, and `NOP`.
- **Test Suite 3 (Final Architectural State)**: Validates final register values ($R0=0\text{xF}$, $R1=0\text{x0}$, $R2=0\text{xF}$, $R3=0\text{x0}$, $PC=0\text{x8}$) at $t = 340\text{ ns}$.

---

## 8. Logic Synthesis & Resource Utilization Results

Synthesis was performed using the **Yosys 0.67 Open Synthesis Engine** (`yosys_synth.ys`). To prevent Dead Code Elimination (DCE) on zero-output top-level ports, explicit `keep` attributes were applied post-elaboration.

### Empirical Primitive Cell Counts (From `sim/statistics.txt`):

| Yosys Technology Primitive | Cell Description | Empirical Count | Sub-Module Location |
| :--- | :--- | :---: | :--- |
| `$_DFFE_PP0P_` | DFF with Enable & Active-High Async Reset | **24** | Register File (16), IR (8) |
| `$_DFF_PP0_` | DFF with Active-Low Async Reset | **9** | Control FSM (5), PC (4) |
| `$_DFF_PP1_` | DFF with Active-High Async Reset | **1** | Control FSM (1) |
| `$_MUX_` | Datapath Multiplexers | **90** | RF Read Ports (46), ROM Lookup (21), ALU (23) |
| `$_OR_` | Logic OR Gates | **112** | ALU Tree (56), RF Logic (42), FSM (14) |
| `$_AND_` | Logic AND Gates | **85** | ALU Tree (43), RF Logic (36), FSM (4), PC (2) |
| `$_NOT_` | Logic NOT Inverters | **43** | ALU Tree (20), ROM (1), FSM (22) |
| `$_XOR_` | Logic XOR Gates | **17** | ALU Tree (14), PC Incrementer (3) |
| **TOTAL PRIMITIVE CELLS** | **All Synthesized Cells** | **381 Cells** | **381 synthesized cells reported by Yosys mapping flow** |

---

## 9. Tools & Environment Setup

- **RTL Simulator**: Icarus Verilog (`iverilog` v11.0+)
- **Waveform Viewer**: GTKWave (`gtkwave` v3.3+)
- **Synthesis Engine**: Yosys Open Synthesis Suite (`yosys` 0.67)
- **CAD Environment**: OSS CAD Suite
- **FPGA Toolchain**: AMD Xilinx Vivado Design Suite (2020.1 or later)

---

## 10. How to Run & Verify

### Step 1: RTL Behavioral Simulation
Compile and execute the self-checking testbench using Icarus Verilog:

```powershell
# Navigate to repository root
cd 03_04_bit_Processor

# Compile Verilog RTL and Testbench
iverilog -g2001 -I ./rtl -o sim/processor_tb.exe tb/processor_tb.v rtl/alu.v rtl/register_file.v rtl/program_counter.v rtl/instruction_register.v rtl/program_memory.v rtl/control_unit.v rtl/processor.v

# Execute Simulation
vvp sim/processor_tb.exe

# View Waveforms in GTKWave
gtkwave sim/processor.vcd
```

---

### Step 2: Yosys Technology Mapping Synthesis
Run the Yosys synthesis script using the OSS CAD Suite environment:

```powershell
# Run Yosys synthesis script
yosys -s yosys_synth.ys
```

Synthesis outputs are automatically exported to `sim/processor_synth.v`, `sim/statistics.txt`, and `sim/hierarchy.txt`.

---

### Step 3: Vivado Automated FPGA Implementation Planning
Execute Vivado in non-interactive batch mode to generate synthesis, placement, routing, STA, DRC, and bitstream artifacts:

```powershell
vivado -mode batch -source scripts/vivado_implementation.tcl -log implementation/vivado_execution.log
```

---

## 11. Architectural Limitations

To maintain microarchitectural simplicity and minimal gate footprint, the following architectural trade-offs were made:
- **4-bit Datapath Width**: Restricts integer range ($0 \dots 15$).
- **4 General-Purpose Registers**: High register pressure.
- **16×8-bit Program ROM**: Caps program size at 16 instructions.
- **Zero Data RAM**: Cannot store dynamic user data structures.
- **Linear Program Flow**: Lacks branch/jump instructions (`BEQ`, `JMP`).
- **Multi-Cycle Control**: Fixed $4.0\text{ CPI}$ ($0.25\text{ IPC}$).

---

## 12. Future Evolution Roadmap

The processor design is structured to evolve across a 10-stage microarchitectural roadmap:
- **Near-Term**: Arithmetic Status Flags ($C, Z, N, V$), Immediate instructions (`LI`), Branching (`BEQ`, `JMP`), and Data RAM (`LD`, `ST`).
- **Mid-Term**: 5-Stage Pipelining (`IF`, `ID`, `EX`, `MEM`, `WB`), Hazard Forwarding Unit, and Dynamic Branch Predictor.
- **Long-Term**: On-Chip Peripherals (UART, SPI, GPIO), Vectored Interrupt Controller (VIC), L1 Caches, and full migration to standard **RISC-V RV32I ISA**.

---

## 13. Author & License

**RITIK ROSHAN**

FoET, UNIVERSITY OF LUCKNOW

- **Design & Verification Lead**: Senior Digital Design & ASIC Verification Engineer
- **Project Repository**: Open-Source Hardware Portfolio Demonstration
- **License**: Released under the [MIT License](LICENSE).
