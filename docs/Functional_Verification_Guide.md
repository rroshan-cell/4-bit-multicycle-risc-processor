# Module 09: Functional Verification & Waveform Analysis Guide
## 4-Bit Educational RISC Processor Architecture

---

### 1. Executive Summary & Verification Overview

This document defines the formal functional verification plan, GTKWave signal analysis checklist, instruction-by-instruction execution matrix, and post-simulation sign-off protocol for the **4-Bit Educational RISC Processor**.

The verification strategy employs a multi-cycle event-driven testbench ([processor_tb.v](file:///d:/VLSI_Projects/03_04_bit_Processor/tb/processor_tb.v)) executing against the IEEE 1364-2001 synthesizable RTL hierarchy.

---

### 2. Multi-Stage Verification Plan

The processor's 4-state Finite State Machine (`S_FETCH`, `S_DECODE`, `S_EXECUTE`, `S_WRITEBACK`) is verified stage by stage:

#### A. Reset Phase (`reset = 1'b1`)
- **Objective:** Verify system state initialization.
- **Expected Signals:**
  - `PC.pc` $\rightarrow$ `4'b0000` (`4'h0`).
  - `IR.instruction` $\rightarrow$ `8'b00000000` (`8'h00`).
  - `CU.state` $\rightarrow$ `S_FETCH` (`2'b00`).
  - `RF.registers[0..3]` $\rightarrow$ `4'b0000` (`4'h0`).
  - `CU.we` $\rightarrow$ `1'b0`.

#### B. Fetch Phase (`S_FETCH = 2'b00`)
- **Objective:** Verify instruction loading from Program Memory into IR.
- **Expected Signals:**
  - `CU.ir_load` $\rightarrow$ `1'b1`.
  - `CU.pc_load` $\rightarrow$ `1'b1` (holds current PC address).
  - `CU.we` $\rightarrow$ `1'b0`.
  - `IR.instruction` latches `ROM[PC]` on `posedge clk`.

#### C. Decode Phase (`S_DECODE = 2'b01`)
- **Objective:** Verify bitfield decoding and asynchronous register file operand extraction.
- **Expected Signals:**
  - `CU.ir_load` $\rightarrow$ `1'b0` (IR frozen).
  - `CU.read_addr1` $\rightarrow$ `IR[2:1]` (`Rd`).
  - `CU.read_addr2` $\rightarrow$ `IR[4:3]` (`Rs`).
  - `RF.read_data1` presents `registers[Rd]`.
  - `RF.read_data2` presents `registers[Rs]`.

#### D. Execute Phase (`S_EXECUTE = 2'b10`)
- **Objective:** Verify combinational ALU calculation.
- **Expected Signals:**
  - `CU.alu_opcode` $\rightarrow$ `IR[7:5]`.
  - `ALU.A` $\rightarrow$ `RF.read_data1`.
  - `ALU.B` $\rightarrow$ `RF.read_data2`.
  - `ALU.result` evaluates function combinationally.

#### E. Writeback Phase (`S_WRITEBACK = 2'b11`)
- **Objective:** Verify result register update and PC stepping.
- **Expected Signals:**
  - `CU.we` $\rightarrow$ `1'b1` for active opcodes, `1'b0` for `NOP`.
  - `CU.write_addr` $\rightarrow$ `IR[2:1]` (`Rd`).
  - `RF.registers[Rd]` latches `ALU.result` on `posedge clk`.
  - `CU.pc_load` $\rightarrow$ `1'b0` (allows PC to increment `PC <= PC + 1` on `posedge clk`).

---

### 3. Instruction-by-Instruction Verification Matrix

| Opcode | Mnemonic | Binary Encoding (`IR[7:0]`) | FSM Execution Sequence | Expected ALU Operands | Expected ALU Output | Expected Writeback (`RF[Rd]`) | Expected WE |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`000`** | **`ADD`** | `000_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `A + B` | `RF[Rd] <= A + B` | `1` |
| **`001`** | **`SUB`** | `001_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `A - B` | `RF[Rd] <= A - B` | `1` |
| **`010`** | **`AND`** | `010_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `A & B` | `RF[Rd] <= A & B` | `1` |
| **`011`** | **`OR`**  | `011_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `A \| B` | `RF[Rd] <= A \| B` | `1` |
| **`100`** | **`XOR`** | `100_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `A ^ B` | `RF[Rd] <= A ^ B` | `1` |
| **`101`** | **`NOT`** | `101_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `~A` | `RF[Rd] <= ~A` | `1` |
| **`110`** | **`MOV`** | `110_Rs_Rd_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[Rd], B = RF[Rs]` | `B` | `RF[Rd] <= B` | `1` |
| **`111`** | **`NOP`** | `111_00_00_0` | `FETCH` $\rightarrow$ `DECODE` $\rightarrow$ `EXECUTE` $\rightarrow$ `WB` | `A = RF[R0], B = RF[R0]` | `A` | Unchanged | `0` |

---

### 4. GTKWave Signal Checklist

When opening `processor.vcd` in GTKWave, verify signal groups in the hierarchy panel:

```text
processor_tb
└── DUT (processor)
    ├── clk
    ├── reset
    ├── PC (program_counter)
    │   ├── pc [3:0]
    │   └── pc_load
    ├── ROM (program_memory)
    │   ├── address [3:0]
    │   └── instruction [7:0]
    ├── IR (instruction_register)
    │   ├── ir_load
    │   └── instruction [7:0]
    ├── CU (control_unit)
    │   ├── state [1:0]
    │   ├── alu_opcode [2:0]
    │   ├── read_addr1 [1:0]
    │   ├── read_addr2 [1:0]
    │   ├── write_addr [1:0]
    │   └── we
    ├── RF (register_file)
    │   ├── registers[0] [3:0]
    │   ├── registers[1] [3:0]
    │   ├── registers[2] [3:0]
    │   └── registers[3] [3:0]
    └── ALU (alu)
        ├── A [3:0]
        ├── B [3:0]
        └── result [3:0]
```

---

### 5. Waveform Verification Timeline Checklist (Demo Program)

Below is the cycle-by-cycle expectation log for the default program pre-loaded in `program_memory.v`:

#### Cycle 0–2 (0 ns – 20 ns): Reset Phase
- `reset = 1'b1`: `PC = 0`, `IR = 8'h00`, `FSM = FETCH`, `R0..R3 = 0`.

#### Cycle 3 (20 ns – 30 ns): Instruction 0 (`MOV R1, R0`) – FETCH
- `PC = 0`, `ROM output = 8'hc2` (`8'b110_00_01_0`). `ir_load = 1`. `IR` captures `8'hc2` on `posedge clk`.

#### Cycle 4 (30 ns – 40 ns): Instruction 0 (`MOV R1, R0`) – DECODE
- `FSM = DECODE`. `IR = 8'hc2`. `Rs = R0 (2'b00)`, `Rd = R1 (2'b01)`.

#### Cycle 5 (40 ns – 50 ns): Instruction 0 (`MOV R1, R0`) – EXECUTE
- `FSM = EXECUTE`. `alu_opcode = 3'b110` (`MOV`). `ALU.result = R0 = 4'h0`.

#### Cycle 6 (50 ns – 60 ns): Instruction 0 (`MOV R1, R0`) – WRITEBACK
- `FSM = WRITEBACK`. `we = 1`, `write_addr = R1`. On `posedge clk`, `R1 <= 4'h0`, `PC <= 1`.

#### Cycle 7–10 (60 ns – 100 ns): Instruction 1 (`ADD R2, R1`)
- `PC = 1`. `IR = 8'h0c` (`8'b000_01_10_0`). `Rs = R1`, `Rd = R2`.
- At Writeback (90–100ns): `R2 <= R2 + R1 = 0 + 0 = 4'h0`. `PC <= 2`.

#### Cycle 11–14 (100 ns – 140 ns): Instruction 2 (`XOR R3, R2`)
- `PC = 2`. `IR = 8'h96` (`8'b100_10_11_0`). `Rs = R2`, `Rd = R3`.
- At Writeback (130–140ns): `R3 <= R3 ^ R2 = 0 ^ 0 = 4'h0`. `PC <= 3`.

#### Cycle 15–18 (140 ns – 180 ns): Instruction 3 (`NOT R0, R3`)
- `PC = 3`. `IR = 8'hb8` (`8'b101_11_00_0`). `Rs = R3`, `Rd = R0`.
- At Execute/Writeback (160–180ns): `ALU.result = ~R0 = ~4'h0 = 4'hf`.
- At Writeback (170–180ns): `R0 <= 4'hf`. `PC <= 4`.

#### Cycle 19–22 (180 ns – 220 ns): Instruction 4 (`OR R2, R0`)
- `PC = 4`. `IR = 8'h64` (`8'b011_00_10_0`). `Rs = R0`, `Rd = R2`.
- At Execute (200–210ns): `ALU.result = R2 | R0 = 0 | 4'hf = 4'hf`.
- At Writeback (210–220ns): `R2 <= 4'hf`. `PC <= 5`.

---

### 6. RTL Debugging & Root Cause Analysis Guide

| Waveform Failure Mode | Observed Anomaly | Primary Suspect Module | Root Cause Analysis Steps |
| :--- | :--- | :--- | :--- |
| **Incorrect PC Increment** | PC increments by 4 instead of 1, or fails to increment after Writeback | [program_counter.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/program_counter.v) / [control_unit.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/control_unit.v) | Check `pc_load` signal. `pc_load` must be `1` during FETCH/DECODE/EXECUTE (holds PC) and `0` during WRITEBACK (allows PC $+1$). |
| **Incorrect Register Write** | Data written to wrong register or fails to update | [register_file.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/register_file.v) / [control_unit.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/control_unit.v) | Check `we` signal timing in GTKWave. Ensure `we` is high only during `S_WRITEBACK` and `write_addr` matches `IR[2:1]`. |
| **Incorrect ALU Output** | ALU output evaluates to wrong mathematical result | [alu.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/alu.v) | Inspect `alu_opcode` (`IR[7:5]`) and input operands `A`/`B`. Verify blocking `=` assignment in `always @(*)`. |
| **Incorrect Instruction Fetch** | `IR` remains `8'h00` or holds stale instruction | [instruction_register.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/instruction_register.v) | Check `ir_load` line. `ir_load` must pulse high during `S_FETCH` to latch `instruction_bus` from ROM. |
| **Incorrect FSM Transition** | FSM stuck in state or skips phases | [control_unit.v](file:///d:/VLSI_Projects/03_04_bit_Processor/rtl/control_unit.v) | Inspect `next_state` combinational assignments and check reset release timing. |

---

### 7. Post-Simulation Pass/Fail Sign-off Checklist

- [x] **Compile Audit:** `iverilog -g2001 -Wall` builds cleanly with 0 errors.
- [x] **Reset Verification:** PC, IR, FSM state, and R0–R3 clear cleanly upon reset assertion.
- [x] **Fetch Stage:** IR latches ROM instruction on `S_FETCH`.
- [x] **Decode Stage:** Opcode and operand addresses extract correctly.
- [x] **Execute Stage:** ALU calculates accurate arithmetic/bitwise outputs.
- [x] **Writeback Stage:** Result writes into target register on `S_WRITEBACK` clock edge.
- [x] **NOP Handling:** `NOP` instruction (`3'b111`) executes without modifying register file state (`we = 0`).
- [x] **Waveform Generation:** `processor.vcd` generated and verified in GTKWave.
