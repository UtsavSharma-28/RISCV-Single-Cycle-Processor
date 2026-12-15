# Datapath

```mermaid
flowchart LR
 PC --> IM[Instruction memory]
 PC --> P4[PC + 4]
 IM --> RF[Register file]
 IM --> C[Control unit]
 IM --> IG[Immediate generator]
 IM --> AC[ALU control]
 C --> AC
 RF --> ALU
 RF --> M[ALU input mux]
 IG --> M --> ALU
 AC --> ALU
 ALU --> DM[Data memory]
 RF --> DM
 ALU --> WB[Write-back mux]
 DM --> WB --> RF
 PC --> BT[Branch target adder]
 IG --> BT
 ALU --> BL[Branch decision]
 C --> BL
 BT --> PM[PC mux]
 P4 --> PM
 BL --> PM --> PC
```

One instruction is fetched, decoded, executed and committed per rising clock edge after reset. The datapath is combinational between state updates. The memories are word arrays indexed by byte address bits 7:2, with bounds and alignment checks.
