# 32-bit Single-Cycle RISC-V Processor

A Verilog HDL implementation of an eight-instruction RV32I subset, functionally verified and implemented through placement and routing on an AMD Artix-7 FPGA using Vivado 2024.1.

## Architecture

The processor fetches, decodes and executes an instruction within one clock cycle. The datapath includes a program counter, instruction memory, register file, immediate generator, ALU, control logic, data memory and write-back/branch multiplexers. Instruction and data memories each contain 64 32-bit words. Register x0 is hardwired to zero. Invalid encodings and invalid memory accesses are ignored rather than handled through architectural traps.

| Format | Instructions |
|---|---|
| R | ADD, SUB, AND, OR |
| I | ADDI, LW |
| S | SW |
| B | BEQ |

## Functional verification

Recorded Vivado behavioral simulation: **28 cycles, 53 checks, 0 errors**. This is directed testing, not full RV32I compliance or exhaustive verification.

## FPGA implementation

Target: `xc7a35tcsg324-1`, Vivado 2024.1, 20 ns clock constraint.

| Metric | Post-route result |
|---|---:|
| LUTs | 1,480 / 20,800 (7.12%) |
| Flip-flops | 3,071 / 41,600 (7.38%) |
| I/O | 133 / 210 |
| BRAM / DSP | 0 / 0 |
| Setup slack (WNS) | +2.362 ns |
| Hold slack (WHS) | +0.329 ns |
| TNS / THS | 0 / 0 ns |
| Routed nets | 4,252 / 4,252 |
| Routing errors | 0 |

Initial synthesis at 100 MHz on `xc7a35tcpg236-1` had WNS -4.282 ns and insufficient I/O capacity. The revised target package and 50 MHz constraint yielded synthesis WNS +5.718 ns and post-route WNS +2.362 ns. This is a relaxed timing target and package change, not an RTL speed optimization.

## Limitations

This is an RV32I subset, not a complete RISC-V core. There is no pipeline, exception handling or peripheral subsystem. Internal timing constraints were met, but external I/O timing is not fully constrained. Board pin assignments, I/O standards and configuration voltage are unspecified; DRC warnings remain. No bitstream or physical FPGA deployment was performed.

Project source and supporting files are pending upload.
