# Formal Instruction Set Architecture (ISA) Specification
## 4-Bit Educational RISC Processor Architecture

---

### 1. Processor Overview

The **4-Bit Educational Processor** is a lightweight, single-issue RISC-style microprocessor architecture designed for hardware synthesis and digital logic education. Built around an 8-bit fixed-width instruction word and a 4-bit uniform datapath, the processor provides deterministic execution of basic arithmetic, logic, and data movement operations.

#### Key Architectural Parameters
| Feature | Parameter / Specification |
| :--- | :--- |
| **Datapath Width** | 4-bit uniform data width |
| **Instruction Width** | 8-bit fixed-length encoding |
| **Register File** | 4 General-Purpose Registers (`R0`–`R3`), 4 bits wide each |
| **Address Space** | 4-bit Program Counter (`PC`), addressing up to 16 instructions ($2^4 = 16$ bytes) |
| **ALU Operations** | 8 core functions (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `NOT`, `MOV`, `NOP`) |
| **Execution Model** | Multi-cycle Harvard/Von-Neumann fetch-decode-execute model |
| **Hardware Standard** | Synthesizable IEEE 1364-2001 Verilog HDL |

---

### 2. Instruction Format Diagram

All instructions are encoded into a uniform 8-bit instruction word stored in the Instruction Register (`IR`). The bitfield allocation is defined as follows:

```text
  7       6       5       4       3       2       1       0
+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+
|     Opcode [2:0]     |   Rs [1:0]    |   Rd [1:0]    | Rsvd  |
+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+
  \_________________/   \_____________/ \_____________/   \___/
     3-bit Opcode        Source Reg (Rs) Dest Reg (Rd)   Reserved (0)
```

#### Bitfield Definitions
- **Opcode (`IR[7:5]`)**: 3-bit operation code defining the ALU or transfer function to execute.
- **Source Register `Rs` (`IR[4:3]`)**: 2-bit address specifying the source register ($R0$ to $R3$) for 2-operand operations or single-source transfers (`MOV`, `NOT`).
- **Destination Register `Rd` (`IR[2:1]`)**: 2-bit address specifying the target destination register ($R0$ to $R3$) where the ALU result is stored.
- **Reserved `Rsvd` (`IR[0]`)**: 1-bit unused field reserved for future extension (e.g., immediate mode bit or shift flags). Must be tied to `1'b0`.

---

### 3. Register Encoding Table

The processor contains a 4-entry register file. Register addresses are encoded using 2-bit binary values:

| Register Name | 2-Bit Binary Code | Hardware Description | Initial / Reset State |
| :--- | :---: | :--- | :---: |
| **`R0`** | `2'b00` | General Purpose Register 0 / Accumulator | `4'b0000` |
| **`R1`** | `2'b01` | General Purpose Register 1 | `4'b0000` |
| **`R2`** | `2'b10` | General Purpose Register 2 | `4'b0000` |
| **`R3`** | `2'b11` | General Purpose Register 3 | `4'b0000` |

---

### 4. Opcode & Instruction Set Summary

The ISA supports 8 operations encoded in the top 3 bits (`IR[7:5]`):

| Opcode (`IR[7:5]`) | Mnemonic | RTL Operation / Transfer Function | Functional Description |
| :---: | :--- | :--- | :--- |
| **`000`** | **`ADD`** | `Rd <= Rd + Rs` | Add `Rs` to `Rd`, store sum in `Rd` |
| **`001`** | **`SUB`** | `Rd <= Rd - Rs` | Subtract `Rs` from `Rd`, store difference in `Rd` |
| **`010`** | **`AND`** | `Rd <= Rd & Rs` | Bitwise AND of `Rd` and `Rs`, store in `Rd` |
| **`011`** | **`OR`**  | `Rd <= Rd \| Rs` | Bitwise OR of `Rd` and `Rs`, store in `Rd` |
| **`100`** | **`XOR`** | `Rd <= Rd ^ Rs` | Bitwise XOR of `Rd` and `Rs`, store in `Rd` |
| **`101`** | **`NOT`** | `Rd <= ~Rs` | Bitwise inversion of `Rs`, store in `Rd` |
| **`110`** | **`MOV`** | `Rd <= Rs` | Copy contents of `Rs` into `Rd` |
| **`111`** | **`NOP`** | `Rd <= Rd` | No Operation; registers remain unchanged |

---

### 5. Instruction Encoding & Execution Examples

#### Example 1: `ADD R1, R2` (Add `R1` to `R2`, store in `R2`)
- **Opcode (`ADD`)**: `3'b000`
- **Source `Rs` (`R1`)**: `2'b01`
- **Destination `Rd` (`R2`)**: `2'b10`
- **Reserved**: `1'b0`
- **Binary Encoding**: `8'b000_01_10_0` $\rightarrow$ **`8'h0C`**
- **Execution Step**: `read_data1 = R2`, `read_data2 = R1` $\rightarrow$ `ALU Result = R2 + R1` $\rightarrow$ `R2 <= ALU Result` on clock edge.

#### Example 2: `SUB R3, R0` (Subtract `R3` from `R0`, store in `R0`)
- **Opcode (`SUB`)**: `3'b001`
- **Source `Rs` (`R3`)**: `2'b11`
- **Destination `Rd` (`R0`)**: `2'b00`
- **Reserved**: `1'b0`
- **Binary Encoding**: `8'b001_11_00_0` $\rightarrow$ **`8'h38`**
- **Execution Step**: `read_data1 = R0`, `read_data2 = R3` $\rightarrow$ `ALU Result = R0 - R3` $\rightarrow$ `R0 <= ALU Result`.

#### Example 3: `MOV R2, R3` (Copy `R2` into `R3`)
- **Opcode (`MOV`)**: `3'b110`
- **Source `Rs` (`R2`)**: `2'b10`
- **Destination `Rd` (`R3`)**: `2'b11`
- **Reserved**: `1'b0`
- **Binary Encoding**: `8'b110_10_11_0` $\rightarrow$ **`8'hD6`**
- **Execution Step**: `read_data2 = R2` $\rightarrow$ `ALU Result = R2` $\rightarrow$ `R3 <= R2`.

---

### 6. Datapath Architecture & Signal Interconnect

```text
                    +-------------------+
                    |  Program Counter  |
                    |       (PC)        |
                    +---------+---------+
                              | [3:0] Address
                              v
                    +-------------------+
                    |  Program Memory   |
                    |    (ROM / RAM)    |
                    +---------+---------+
                              | [7:0] Instruction
                              v
                    +-------------------+
                    |    Instruction    |
                    |   Register (IR)   |
                    +---------+---------+
                              |
       +----------------------+----------------------+
       | [7:5] Opcode         | [4:3] Rs             | [2:1] Rd
       v                      v                      v
+--------------+     +------------------+   write_data
| Control Unit |     |  Register File   |<---------------+
|   Decoder    |     |  (R0-R3, 4x4b)   |                |
+------+-------+     +----+--------+----+                |
       |                  |        |                     |
       | alu_opcode       | read1  | read2               |
       v                  v        v                     |
+---------------------------------------+                |
|       Arithmetic Logic Unit (ALU)     |                |
|           result = ALU(A, B)          |----------------+
+---------------------------------------+
```

1. **Instruction Fetch (IF):** The Program Counter (`PC`) outputs a 4-bit address to the Program Memory. Memory returns an 8-bit instruction captured by the `Instruction Register (IR)`.
2. **Instruction Decode (ID):**
   - Bits `IR[7:5]` drive the `Control Unit` to generate the 3-bit ALU opcode and Write Enable (`we`).
   - Bits `IR[4:3]` (`Rs`) connect to `read_addr2` (Operand B).
   - Bits `IR[2:1]` (`Rd`) connect to `read_addr1` (Operand A) and `write_addr`.
3. **Execution & Writeback (EX/WB):**
   - The `ALU` performs the specified operation on `Operand A` (`Rd`) and `Operand B` (`Rs`).
   - On the next active clock edge, the ALU `result` is written back to destination register `Rd` in the Register File.

---

### 7. Design Rationale

1. **Fixed-Length Encoding Simplicity:**
   - 8-bit fixed-width instructions eliminate complex multi-byte decoding trees or variable-length fetch aligners, making the decoder lightweight and low latency.

2. **Orthogonal Register Specification (`Rs`, `Rd`):**
   - Dedicating explicit 2-bit fields for source (`Rs`) and destination (`Rd`) allows simultaneous dual-port register file lookup without requiring additional pipeline decode cycles.

3. **2-Operand Accumulator-Style Execution:**
   - Destination register `Rd` serves dual roles as both input Operand A and output Destination. This optimizes instruction word width while mirroring classical 8085 / x86 ALU semantics.

4. **1-Bit Reserved Field (`IR[0]`):**
   - Preserves future-proofing capability for immediate addressing mode extensions (`MOV Rd, #imm`) or condition code flags (`Zero`, `Carry`) without altering the 8-bit instruction boundary.
