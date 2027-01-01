# 4-Bit ALU in Verilog — Exhaustive Reference-Model Verification

A combinational **4-bit Arithmetic Logic Unit (ALU)** verified in Verilog using **Icarus Verilog 12.0** (`-Wall -g2012`) and **EPWave** on EDA Playground with an exhaustive 4,096-vector self-checking testbench.

## Repository Contents (`alu_4bit/`)
- `design.sv` — Latch-free 4-bit ALU RTL (`alu_4bit`) with `` `timescale 1ns/1ps `` and a 3-bit opcode `case` selector
- `testbench.sv` — Self-checking reference-model testbench (`tb_alu_4bit`) looping over all 4,096 `(opcode, a, b)` combinations, counting mismatches, and printing `PASS` or `FAIL`
- `waveform_alu_4bit.png` — EPWave capture of the `0ps` to `4,096,000ps` sweep showing DUT outputs tracking the golden reference signals with `mismatches = 0`
- `README.md` — Project documentation and verification summary
- **EDA Playground:** `https://edaplayground.com/x/jB9K`

## 3-Bit Opcode Table

| `opcode[2:0]` | Operation | Expression | Flags Affected |
| :--- | :--- | :--- | :--- |
| `000` | ADD | `a + b` | Zero, Carry, Overflow |
| `001` | SUB (2's comp) | `a + (~b) + 1` | Zero, Carry, Overflow |
| `010` | AND | `a & b` | Zero |
| `011` | OR | `a \| b` | Zero |
| `100` | XOR | `a ^ b` | Zero |
| `101` | SHL | `a << 1` | Zero, Carry (`a[3]`) |
| `110` | SHR | `a >> 1` | Zero, Carry (`a[0]`) |
| `111` | NOP / Unused | `4'b0000` | Zero |

## Status Flags
- **Zero (`zero`)**: `1` when `result == 4'b0000`.
- **Carry (`carry`)**: Unsigned carry-out for `ADD`, 2's complement carry-out (`1` = no borrow, `0` = borrow) for `SUB`, `a[3]` for `SHL`, and `a[0]` for `SHR`.
- **Overflow (`overflow`)**: Signed 2's complement overflow for `ADD` (`(a[3] == b[3]) && (result[3] != a[3])`) and `SUB` (`(a[3] != b[3]) && (result[3] != a[3])`).

## Verification Results
- **Total vectors tested:** `4096` (`8 opcodes x 16 a x 16 b`, `1ns` per step -> `4,096,000ps`)
- **Total mismatches:** `0`
- **Status:** `PASS`

![4-Bit ALU 4,096-Vector Waveform](waveform_alu_4bit.png)

> Note: The waveform provides a high-level visual confirmation of the `0ps`–`4,096,000ps` sweep alongside the reference signals (`exp_result`, `exp_carry`, `exp_overflow`, `exp_zero`); the simulation log is the primary proof of the 4,096-vector check.