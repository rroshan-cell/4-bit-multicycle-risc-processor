# MODULE 20: FUTURE ARCHITECTURAL ROADMAP REPORT
**Industry-Grade 4-Bit Multi-Cycle RISC Processor**  
**Document Control**: Near-Term, Mid-Term & Long-Term Microarchitectural Evolution  
**Standard**: IEEE 1364-2001 Verilog HDL  
**Role**: Principal CPU Architect  

> **ENGINEERING COMPLIANCE NOTICE**:  
> *This document defines the technical roadmap for future hardware revisions of the **4-Bit Multi-Cycle RISC Processor**. In compliance with semiconductor industry standards, **no hardware measurements (MHz), power figures (mW), timing slacks (ns), or benchmark scores have been fabricated.** Hardware validation on an FPGA board was **not performed** due to board unavailability. Quantitative baseline metrics rely strictly on verified IEEE 1364-2001 RTL code and empirical Yosys synthesis results (381 synthesized cells reported by the Yosys technology mapping flow, 34 D Flip-Flops).*

---

## Section 1 — Executive Summary

This report establishes the strategic engineering roadmap for evolving the **4-Bit Multi-Cycle RISC Processor** from its current educational baseline (381 synthesized cells reported by the Yosys technology mapping flow) into a production-grade 32-bit RISC core. The roadmap is partitioned into three distinct implementation phases: **Near-Term (ISA & Control Expansion)**, **Mid-Term (Pipelining & Hazard Management)**, and **Long-Term (SoC Integration & RISC-V Migration)**.

```
  FUTURE ARCHITECTURAL ROADMAP TIMELINE
  +-----------------------------------------------------------------+
  | NEAR-TERM (Phase 1: ISA & Memory Expansion)                     |
  |  - Arithmetic Flags (C, Z, N, V) & Immediate Instructions (LI)   |
  |  - Conditional & Unconditional Branches (BEQ, BNE, JMP)         |
  |  - Data RAM Subsystem & Load/Store Unit (LD, ST)                |
  +-----------------------------------------------------------------+
                                  |
                                  v
  +-----------------------------------------------------------------+
  | MID-TERM (Phase 2: 5-Stage Pipelining & Hazard Units)           |
  |  - 5-Stage Pipeline Registers (IF/ID, ID/EX, EX/MEM, MEM/WB)     |
  |  - Data Forwarding Unit & Load-Use Hazard Stall Unit            |
  |  - Branch Prediction Unit (2-Bit Saturating Counter)            |
  +-----------------------------------------------------------------+
                                  |
                                  v
  +-----------------------------------------------------------------+
  | LONG-TERM (Phase 3: SoC Peripherals & RISC-V Migration)         |
  |  - Peripherals: UART, SPI, I2C, GPIO Controllers & DMA Engine   |
  |  - Vectored Interrupt Controller (VIC) & L1 I/D Caches          |
  |  - Formal Migration to Standard RISC-V RV32I Architecture       |
  +-----------------------------------------------------------------+
```

---

## Section 2 — Near-Term Upgrades (Phase 1: ISA & Control Expansion)

The Near-Term phase enhances software flexibility while maintaining the baseline multi-cycle execution engine.

### 2.1 Arithmetic Status Flags ($C, Z, N, V$)
- **Technical Description**: Instantiate a 4-bit Status Flag Register updated by the ALU on arithmetic operations:
  - **Carry ($C$)**: Set if an unsigned addition overflows or subtraction borrows.
  - **Zero ($Z$)**: Set if the 4-bit ALU result is `4'b0000`.
  - **Negative ($N$)**: Set if the MSB of the result is `1`.
  - **Overflow ($V$)**: Set if signed two's complement arithmetic overflows.
- **Engineering Effort**: Low (1–2 engineering weeks).
- **Expected Benefits**: Enables conditional branching logic based on arithmetic comparisons.
- **Verification Impact**: Extends assertion checks to verify flag state updates following arithmetic operations.

### 2.2 Immediate Instructions (`LI`, `ADDI`)
- **Technical Description**: Introduce 2-byte instruction encodings or immediate field decoding allowing constants to be loaded directly into registers ($R_d \leftarrow \text{Immediate}$).
- **Engineering Effort**: Low (1 engineering week).
- **Expected Benefits**: Eliminates the need to load constants through memory lookup.

### 2.3 Branch & Jump Instructions (`BEQ`, `BNE`, `JMP`)
- **Technical Description**: Modify the Program Counter logic by adding a 2:1 Branch Multiplexer, allowing `PC` to be loaded with a target address when branch conditions are met ($Z=1$ for `BEQ`, $Z=0$ for `BNE`).
- **Engineering Effort**: Moderate (2 engineering weeks).
- **Expected Benefits**: Enables non-linear execution, loops (`WHILE`, `FOR`), and conditional branching.

### 2.4 Data RAM Subsystem (`LOAD` / `STORE`)
- **Technical Description**: Integrate a 16×4-bit dual-port Data RAM block and add `LD` ($R_d \leftarrow \text{RAM}[R_s]$) and `ST` ($\text{RAM}[R_s] \leftarrow R_d$) opcodes.
- **Engineering Effort**: Moderate (2–3 engineering weeks).
- **Expected Benefits**: Enables dynamic variable storage and data structure processing.

---

## Section 3 — Mid-Term Upgrades (Phase 2: Pipelining & Hazard Management)

The Mid-Term phase transforms the multi-cycle engine ($IPC = 0.25$) into a high-throughput 5-stage pipelined core ($IPC \approx 0.90–0.95$).

### 3.1 5-Stage Pipeline Registers
- **Technical Description**: Insert four pipeline register bridges separating the processor into five parallel processing stages:
  1. **Instruction Fetch (IF)**: `PC` generation & ROM fetch.
  2. **Instruction Decode (ID)**: Register File read & control decoding.
  3. **Execute (EX)**: ALU evaluation.
  4. **Memory Access (MEM)**: Data RAM read/write.
  5. **Writeback (WB)**: Register File write.
- **Engineering Effort**: High (4–6 engineering weeks).
- **Expected Benefits**: Increases instruction throughput by $\approx 3.6\times$ ($IPC \approx 0.90$).

### 3.2 Data Forwarding Unit & Stall Engine
- **Technical Description**: Add a Data Forwarding Unit to bypass ALU results directly from `EX/MEM` or `MEM/WB` pipeline registers back to the ALU inputs, resolving Read-After-Write (RAW) data hazards without inserting stall cycles. Add a Hazard Detection Unit to insert 1 bubble cycle on Load-Use hazards.
- **Engineering Effort**: High (4 engineering weeks).
- **Expected Benefits**: Maintains high pipeline efficiency during consecutive register dependencies.

### 3.3 Dynamic Branch Predictor
- **Technical Description**: Instantiate a 2-bit Saturating Counter Branch Prediction Unit to predict branch direction during `IF`, flushing invalid instructions on mispredictions.
- **Engineering Effort**: High (3–4 engineering weeks).
- **Expected Benefits**: Reduces branch penalty stall cycles.

---

## Section 4 — Long-Term Upgrades (Phase 3: System-on-Chip & RISC-V Migration)

The Long-Term phase scales the architecture into a full 32-bit embedded System-on-Chip (SoC).

```
  LONG-TERM SYSTEM-ON-CHIP (SoC) BLOCK DIAGRAM
  +-----------------------------------------------------------------+
  | 32-Bit Pipelined Core (RV32I ISA) + L1 I/D Caches              |
  +-----------------------------------------------------------------+
                                  |
                                  v  AMBA AHB/AXI System Bus Matrix
  +-----------------------+-----------------------+-----------------+
  | Vectored Interrupt (VIC)| DMA Controller Engine| On-Chip SRAM    |
  +-----------------------+-----------------------+-----------------+
  | UART Serial Interface | SPI / I2C Controllers | 32-bit GPIO Port|
  +-----------------------+-----------------------+-----------------+
```

### 4.1 On-Chip Peripherals (UART, SPI, I2C, GPIO, DMA)
- **Technical Description**: Integrate standard communication peripherals mapped into a memory-mapped I/O (MMIO) address space, supported by a Direct Memory Access (DMA) engine for high-speed block transfers.
- **Engineering Effort**: Very High (8–12 engineering weeks).

### 4.2 Vectored Interrupt Controller (VIC) & L1 Caches
- **Technical Description**: Add a 16-channel Vectored Interrupt Controller and integrated L1 Instruction/Data Caches.
- **Engineering Effort**: Very High (8 engineering weeks).

### 4.3 RISC-V RV32I ISA Migration
- **Technical Description**: Migrate instruction encoding to standard 32-bit RISC-V RV32I base integer ISA, providing full compatibility with GNU GCC toolchains and real-time operating systems (FreeRTOS).
- **Engineering Effort**: Major Architecture Migration (12–16 engineering weeks).

---

## Section 5 — Summary Roadmap Matrix

| Roadmap Phase | Target Milestone Feature | Engineering Effort | Primary Expected Benefit | Verification Impact |
| :--- | :--- | :---: | :--- | :--- |
| **Near-Term** | Arithmetic Flags ($C, Z, N, V$) | 1–2 Weeks | Enables conditional logic | Adds flag assertion checks |
| **Near-Term** | Branch & Jump (`BEQ`, `JMP`) | 2 Weeks | Enables program loops | Requires non-linear PC testing |
| **Near-Term** | Data RAM (`LOAD`/`STORE`) | 2–3 Weeks | Dynamic data memory | RAM read/write verification |
| **Mid-Term** | 5-Stage Pipelining | 4–6 Weeks | Increases IPC from 0.25 to ~0.90 | Complex hazard assertions |
| **Mid-Term** | Data Forwarding Unit | 4 Weeks | Resolves RAW dependencies | Pipeline hazard coverage |
| **Long-Term** | SoC Peripherals (UART/GPIO) | 8–12 Weeks | Real-world peripheral I/O | Peripheral testbench integration |
| **Long-Term** | RISC-V RV32I Migration | 12–16 Weeks | Full GCC & RTOS compatibility | Industrial compliance suites |

---

## Section 6 — Conclusion

The Future Architectural Roadmap provides a structured, phased evolution plan for the **4-Bit Multi-Cycle RISC Processor**. By progressing systematically through Near-Term ISA enhancements, Mid-Term 5-stage pipelining, and Long-Term RISC-V SoC integration, the processor design transitions cleanly from a 381-cell educational baseline into an industrial-grade 32-bit microcontroller platform.
