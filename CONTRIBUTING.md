# CONTRIBUTING TO 4-BIT MULTI-CYCLE RISC PROCESSOR

Thank you for your interest in contributing to the **4-Bit Multi-Cycle RISC Processor** project! This repository follows open-source digital design standards.

---

## 1. Coding Standards & Guidelines

1. **IEEE 1364-2001 Verilog Compliance**:
   - All RTL design files in `rtl/` MUST comply strictly with IEEE 1364-2001 Verilog HDL (`read_verilog` / `iverilog -g2001`).
   - Do NOT use SystemVerilog features (e.g. `logic`, `always_ff`, `always_comb`, packages, or interfaces).
2. **Formatting & Naming Rules**:
   - Use 2-space indentation.
   - Module names MUST match file basenames (e.g., `module alu` inside `rtl/alu.v`).
   - Signal names use `lowercase_snake_case`.
   - Parameter and macro names use `UPPERCASE_SNAKE_CASE`.
3. **Reset & Clock Rules**:
   - All sequential logic must use active-high asynchronous reset (`posedge clk or posedge reset`).
   - No latch inferences permitted; default values must be assigned in all combinational branches (`always @(*)`).

---

## 2. Contribution & Pull Request (PR) Flow

1. **Fork & Branch**:
   - Fork this repository and create a feature branch: `git checkout -b feature/my-feature`.
2. **Verification Requirement**:
   - Run local compilation and testbench verification before opening a PR:
     ```powershell
     iverilog -g2001 -I ./rtl -o sim/processor_tb.exe tb/processor_tb.v rtl/*.v
     vvp sim/processor_tb.exe
     ```
   - Confirm that all 28 automated assertions pass cleanly.
3. **Commit & Submit**:
   - Write clear commit messages.
   - Submit a Pull Request targeting the `main` branch with a description of changes and verification evidence.
