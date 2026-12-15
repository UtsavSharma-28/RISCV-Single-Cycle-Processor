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

See [datapath diagram](docs/architecture.md) and [RTL schematic](docs/RTL_Schematic.svg).

## RTL modules

| File | Function |
|---|---|
| riscv_top.v | Integrates the datapath and control |
| program_counter.v | Stores current instruction address |
| pc_plus4.v | Computes sequential address |
| instruction_memory.v | Asynchronous instruction fetch |
| register_file.v | Register reads and writes |
| immediate_generator.v | Immediate extraction and sign extension |
| control_unit.v | Opcode decoding |
| alu_control.v | ALU operation selection |
| alu.v | Arithmetic and logical operations |
| data_memory.v | Word loads and stores |
| adder.v | Branch target calculation |
| branch_logic.v | Branch decision |
| multiplexers.v | Datapath selection |

## Functional verification

The self-checking testbench `testbench/tb_riscv.v` checks PC updates, register values, memory values, taken/not-taken branches, backward branches, x0 protection and invalid accesses. Recorded Vivado behavioral simulation: **28 cycles, 53 checks, 0 errors**. This is a directed test, not full RV32I compliance or exhaustive verification.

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

![Implemented FPGA device layout](docs/FPGA_Implementation.png)

See [reports](results/README.md) for the recorded runs.

## Reproduce with Vivado

From a terminal with Vivado 2024.1 available, run from the repository root:

```sh
vivado -mode batch -source build_project.tcl
```

The script creates `build/`, imports the RTL, memory file, testbench and timing constraint, runs behavioral simulation, synthesis and routing, and exports fresh reports. It does not generate a bitstream. The initial scripted implementation reproduced the recorded post-route results; the corrected simulation launch sequence was separately retested and passed. The entire corrected script has not been rerun end-to-end. Tool versions and implementation settings may affect results.

## Repository structure

- `rtl/`: Verilog modules
- `testbench/`: directed self-checking simulation
- `programs/`: memory initialization and assembly listing
- `constraints/`: clock constraint
- `docs/`: architecture and implementation visuals
- `results/`: recorded synthesis and implementation reports
- `build_project.tcl`: project recreation script

## Limitations

This is an RV32I subset, not a complete RISC-V core. There is no pipeline, exception handling or peripheral subsystem. Internal timing constraints were met, but external I/O timing is not fully constrained. Board pin assignments, I/O standards and configuration voltage are unspecified; DRC warnings remain. No bitstream or physical FPGA deployment was performed.
