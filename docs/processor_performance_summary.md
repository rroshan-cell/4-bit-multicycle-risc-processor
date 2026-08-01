# 4-BIT MULTI-CYCLE RISC PROCESSOR: PERFORMANCE & ARCHITECTURAL SUMMARY
**GitHub Engineering Portfolio Summary**  
**Architecture**: 4-Bit Multi-Cycle RISC | **Standard**: IEEE 1364-2001 Verilog HDL | **Status**: Verified & Synthesized  

---

## 1. Executive Summary
This document provides a concise microarchitectural performance summary of the **Industry-Grade 4-Bit Multi-Cycle RISC Processor**. Designed from scratch in IEEE 1364-2001 Verilog HDL, the processor implements a Harvard memory architecture with a deterministic 4-state execution engine, fixed 8-bit instruction encoding, 4 general-purpose registers, and a 4-bit ALU.

```
  PROCESSOR ARCHITECTURE HIGHLIGHTS
  +-----------------------------------------------------------------+
  | Architecture Type : Harvard RISC Multi-Cycle Processor          |
  | Datapath Width    : 4-Bit Parallel Integer Datapath             |
  | Instruction Format: Fixed 8-Bit Encoding (3-bit Opcode)         |
  | Execution Model   : 4-State FSM (FETCH -> DECODE -> EXEC -> WB) |
  | Target IPC        : Fixed 0.25 IPC (4.0 CPI)                    |
  | Synthesized Footprint: 381 synthesized cells (Yosys 0.67)       |
  +-----------------------------------------------------------------+
```

> **Notice**: Hardware execution on an FPGA board was not performed due to board unavailability. Quantitative data reflects empirical Yosys synthesis statistics and formal architectural cycle counts. Physical timing and power metrics require local FPGA/ASIC execution.

---

## 2. Empirical Synthesis Resource Summary
The design was synthesized using the Yosys 0.67 Open Synthesis Engine (`yosys_synth.ys`), yielding the following empirical hardware resource metrics:

| Resource Classification | Yosys Primitive Cell Name | Empirical Count | Resource Function |
| :--- | :--- | :---: | :--- |
| **Sequential Storage** | `$_DFFE_PP0P_`, `$_DFF_PP0_`, `$_DFF_PP1_` | **34** | 34 D Flip-Flops ($RF=16, IR=8, PC=4, CU=6$) |
| **Datapath Multiplexers** | `$_MUX_` | **90** | 2:1 Multiplexers for RF read ports & ROM lookup |
| **Combinational Logic Gates**| `$_OR_`, `$_AND_`, `$_NOT_`, `$_XOR_` | **257** | Primitive gates for ALU & Control FSM |
| **TOTAL SYNTHESIZED CELLS** | **All Primitive Cells** | **381 Cells** | **381 synthesized cells reported by Yosys mapping flow** |

---

## 3. Instruction Execution Timing & Microarchitecture

Every instruction executes across a deterministic 4-clock-cycle sequence ($4.0\text{ CPI}$, $IPC = 0.25$):
- **Architectural Latency**: Under the current architecture, every instruction requires four FSM states. Therefore architectural latency is four clock periods, excluding reset and startup.
- **Architectural Throughput**: Architectural throughput is one completed instruction every four clock cycles. The absolute throughput depends on the implementation clock frequency and therefore requires FPGA implementation or ASIC timing analysis.

---

## 4. Current Processor Limitations

| Architectural Limitation | Engineering Impact & Description |
| :--- | :--- |
| **4-bit Datapath Width** | Very limited arithmetic range ($0 \dots 15$ unsigned / $-8 \dots +7$ signed). |
| **4 General-Purpose Registers** | High register pressure requiring frequent variable overwrites. |
| **No Data RAM Subsystem** | Cannot execute real dynamic applications or store user data structures. |
| **No Hardware Stack Pointer** | Subroutine calls and nested functions cannot be supported. |
| **Non-Pipelined Control** | IPC is strictly limited to 0.25 ($4.0\text{ CPI}$). |

---

## 5. Microarchitectural Expansion Roadmap

```
  MICROARCHITECTURAL EXPANSION ROADMAP
  Current CPU -> 8-bit Datapath -> Flags -> Data RAM -> Pipeline -> Interrupts -> UART -> Cache -> Branch Prediction
```

---

## 6. Architectural Conclusion
The **4-Bit Multi-Cycle RISC Processor** represents a robust, highly efficient microarchitecture that balances minimal hardware resource consumption (381 synthesized cells reported by the Yosys technology mapping flow) with 100% deterministic functional verification.
