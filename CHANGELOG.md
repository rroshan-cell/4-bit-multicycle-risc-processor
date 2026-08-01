# CHANGELOG

All notable changes to the **Industry-Grade 4-Bit Multi-Cycle RISC Processor** project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.0.0] - 2026-08-01

### Added
- **RTL Processor Modules (`rtl/`)**:
  - `alu.v`: 4-bit Arithmetic Logic Unit (ADD, SUB, AND, OR, XOR, NOT, MOV).
  - `register_file.v`: 4×4-bit dual-read, single-write General-Purpose Register File ($R0 \dots R3$).
  - `program_counter.v`: 4-bit Program Counter register.
  - `instruction_register.v`: 8-bit Instruction Register.
  - `program_memory.v`: 16×8-bit combinational ROM memory matrix.
  - `control_unit.v`: 4-state Finite State Machine controller (`S_FETCH`, `S_DECODE`, `S_EXECUTE`, `S_WRITEBACK`).
  - `processor.v`: Top-level structural integration.
- **Verification Infrastructure (`tb/`)**:
  - `processor_tb.v`: Self-checking testbench featuring 28 automated assertions (100% pass rate verified via Icarus Verilog).
- **Synthesis Engine (`yosys_synth.ys`)**:
  - Yosys 0.67 technology mapping script preserving sub-module hierarchy and preventing Dead Code Elimination (DCE).
  - Empirical synthesis output verified: 381 primitive cells, 34 D Flip-Flops.
- **FPGA Implementation Readiness (`constraints/`, `scripts/`, `docs/`)**:
  - `constraints/processor_template.xdc`: Xilinx Design Constraints for Digilent Basys-3 FPGA (`xc7a35tcpg236-1`).
  - `scripts/vivado_implementation.tcl`: Non-interactive Vivado synthesis, placement, routing, STA, DRC, and bitstream automation script.
- **Comprehensive Engineering Documentation (`docs/`)**:
  - Modules 11–20 documentation reports covering synthesis readiness, post-synthesis verification, FPGA implementation planning, performance analysis, architecture evaluation, design tradeoffs, and future scalability.
