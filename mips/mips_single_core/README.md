# Single-Cycle RISC-V CPU (RV32I) in Verilog

!\[ISA](https://img.shields.io/badge/ISA-RV32I%20(31%20instr)-blue)
!\[Tests](https://img.shields.io/badge/tests-29%2F29%20passing-brightgreen)
!\[Simulator](https://img.shields.io/badge/simulator-Vivado%20XSim%202026.1-blue)
!\[Status](https://img.shields.io/badge/status-simulation--verified-yellow)

A from-scratch, single-cycle 32-bit RISC-V core written in Verilog and verified
in Xilinx Vivado with a self-checking testbench. One instruction fetches,
decodes, executes, accesses memory and writes back between two clock edges: no
pipeline, no hazards, no stalls. It is the clean baseline for the multicycle
and pipelined versions planned below.

> \*\*Scope:\*\* all results below come from behavioral simulation. The design has
> not been synthesized or run on hardware yet.

## Highlights

* Complete single-cycle datapath: PC, instruction memory, control unit,
ALU, register file, immediate generator, data memory and write-back mux.
* **31 RV32I instructions** implemented and executed in the regression program.
* **29 / 29 checks pass**, 0 failures (Vivado XSim, simulation ends at 1122 ns).
* All 6 branch types verified **taken and not taken**; JAL and JALR link
addresses verified.
* Expected values come from an **independent Python reference model**
(`scripts/gen\_tests.py`), not from the CPU under test.
* Unknown opcodes decode to a safe NOP.

## Supported instructions

|Category|Instructions|Status|
|-|-|-|
|Register-register|ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU|Implemented, verified|
|Immediate ALU|ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI|Implemented, verified|
|Upper immediate|LUI, AUIPC|Implemented, verified|
|Memory|LW, SW|Implemented, verified|
|Branches|BEQ, BNE, BLT, BGE, BLTU, BGEU|Implemented, verified (both directions)|
|Jumps|JAL, JALR|Implemented, verified|
|Byte / halfword memory|LB, LH, LBU, LHU, SB, SH|Not implemented|
|System|FENCE, ECALL, EBREAK|Not implemented|
|M extension|MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU|Test program written (`sw/program\_m.hex`), **not yet run**|

## Architecture

```mermaid
flowchart LR
    PC\[PC] --> IM\[Instruction Memory]
    IM --> CU\[Control Unit + ALU Control]
    IM --> RF\[Register File]
    IM --> IG\[Imm Gen]
    RF --> ALU\[ALU]
    IG --> ALU
    PC --> ALU
    ALU --> DM\[Data Memory]
    DM --> WB\[Result Mux]
    ALU --> WB
    WB --> RF
    ALU --> BR\[Branch logic + PC+imm adder]
    BR --> NPC\[Next-PC Mux]
    NPC --> PC
    CU -. control signals .-> RF
    CU -. control signals .-> ALU
    CU -. control signals .-> DM
```

### Modules

|Module|File|Role|
|-|-|-|
|`riscv\_top`|`rtl/riscv\_top.v`|PC, next-PC mux, ALU input muxes, branch resolution, write-back mux, wiring|
|`control\_unit`|`rtl/control\_unit.v`|Opcode to control signals (`reg\_write`, `alu\_src\_a/b`, `mem\_write`, `result\_src`, `branch`, `jump`, `alu\_op`, `imm\_src`)|
|`alu\_control`|`rtl/alu\_control.v`|`alu\_op` + `funct3` + `funct7` + opcode bit 5 to the 4-bit ALU operation|
|`alu`|`rtl/alu.v`|Arithmetic/logic unit with `zero`, `lt` (signed) and `ltu` (unsigned) flags|
|`imm\_gen`|`rtl/imm\_gen.v`|Extracts and sign-extends I, S, B, U and J immediates|
|`register\_file`|`rtl/register\_file.v`|32 x 32-bit registers, two async read ports, one sync write port, async reset, x0 never written|
|`instr\_mem`|`rtl/instr\_mem.v`|Instruction ROM, loaded from `program.hex` with `$readmemh`|
|`data\_memory`|`rtl/data\_memory.v`|256-word RAM (`address\[9:2]`), sync write, async read|

### Control signals

|Instruction|reg\_write|alu\_src\_a|alu\_src\_b|mem\_write|result\_src|branch|jump|alu\_op|imm\_src|
|-|-|-|-|-|-|-|-|-|-|
|R-type|1|00|0|0|00|0|0|10|000|
|I-type ALU|1|00|1|0|00|0|0|10|000|
|LW|1|00|1|0|01|0|0|00|000|
|SW|0|00|1|1|00|0|0|00|001|
|Branch|0|00|0|0|00|1|0|01|010|
|LUI|1|00|0|0|11|0|0|00|011|
|AUIPC|1|01|1|0|00|0|0|00|011|
|JAL|1|00|0|0|10|0|1|00|100|
|JALR|1|00|1|0|10|0|1|00|000|

`alu\_src\_a`: 00 = rs1, 01 = PC, 10 = zero. `result\_src`: 00 = ALU, 01 = memory,
10 = PC+4, 11 = immediate. `imm\_src`: 000 = I, 001 = S, 010 = B, 011 = U, 100 = J.

## Repository layout

```
rtl/
  riscv\_top.v        top-level datapath
  control\_unit.v     main decoder
  alu\_control.v
  alu.v
  imm\_gen.v
  register\_file.v
  instr\_mem.v
  data\_memory.v
tb/
  riscv\_full\_tb.v    self-checking regression testbench (29 checks)
  control\_unit\_tb.v  self-checking unit test for the control unit
sw/
  program.hex        regression program (97 instructions)
  program\_m.hex      M-extension test program (not yet run)
scripts/
  gen\_tests.py       mini assembler + reference model; regenerates the hex
                     files and prints the expected results
README.md
LICENSE
```

## Verification

### Method

* **Directed program.** `sw/program.hex` holds 97 instructions (101 execute,
because of the loop). Every result is written to data memory with `SW`.
* **Independent reference model.** `scripts/gen\_tests.py` assembles the program
and runs it through a separate software RV32I model to produce the expected
values.
* **Self-checking testbench.** `tb/riscv\_full\_tb.v` releases reset, waits for the
program to finish, then compares data memory words 0 to 28 with `===`, so an
unknown `X` counts as a failure.
* **Branch scoring.** Each correctly handled branch adds 1 to a counter and a
wrong one adds 100. A final value of exactly 12 means all 12 branch cases
behaved correctly.
* **Jump check.** A bad instruction placed after JAL and JALR adds 100 if it
ever executes.

Operands are `x1 = 10`, `x2 = 3`, `x3 = -5` (`0xFFFFFFFB`), so signed and
unsigned compares and logical and arithmetic shifts give different answers.

### Results (29 / 29 pass)

|mem|Test|Expected|
|-|-|-|
|0|add 10,3|`0x0000000d`|
|1|sub 10,3|`0x00000007`|
|2|and 10,3|`0x00000002`|
|3|or 10,3|`0x0000000b`|
|4|xor 10,3|`0x00000009`|
|5|sll 10,3|`0x00000050`|
|6|srl 10,3|`0x00000001`|
|7|sra -5,3|`0xffffffff`|
|8|slt -5,10|`0x00000001`|
|9|sltu -5,10|`0x00000000`|
|10|addi x1,100|`0x0000006e`|
|11|andi x1,6|`0x00000002`|
|12|ori x1,5|`0x0000000f`|
|13|xori x1,15|`0x00000005`|
|14|slti x3,0|`0x00000001`|
|15|sltiu x1,11|`0x00000001`|
|16|slli x1,4|`0x000000a0`|
|17|srli x1,1|`0x00000005`|
|18|srai x3,1|`0xfffffffd`|
|19|lui 0x12345|`0x12345000`|
|20|auipc 1 (at PC 172)|`0x000010ac`|
|21|lw mem\[0]|`0x0000000d`|
|22|lw mem\[5]|`0x00000050`|
|23|write to x0 stays 0|`0x00000000`|
|24|branch score (12 = all correct)|`0x0000000c`|
|25|jal link address|`0x00000150`|
|26|jalr link address|`0x0000015c`|
|27|jump skip check (12 = nothing leaked)|`0x0000000c`|
|28|loop sum 5+4+3+2+1|`0x0000000f`|

Expected console output ends with `ALL 29 CHECKS PASSED`.

### Coverage matrix

|Area|Check|Status|
|-|-|-|
|Integration|Every implemented instruction executed at least once|Passed|
|Integration|All 6 branch types, taken and not taken|Passed|
|Integration|JAL / JALR link values and skipped instructions|Passed|
|Integration|Backward-branch loop|Passed|
|Integration|LW after SW to the same address|Passed|
|Integration|x0 hard-wired to zero|Passed|
|Unit|`control\_unit`: 9 opcodes, unknown opcodes, 128-opcode sweep (`tb/control\_unit\_tb.v`)|Written, run pending|
|Unit|`alu`, `alu\_control`, `imm\_gen`, `register\_file`, memories in isolation|Not written|
|Integration|M extension, including divide by zero (`sw/program\_m.hex`)|Prepared, not yet run|
|Corner cases|Overflow, INT\_MIN, shift by 0 and 31, all-ones and zero operands|Planned|
|Corner cases|Odd JALR target, out-of-range data address, mid-run reset|Planned|
|Randomized|Random instruction streams compared against the reference model|Planned|
|Implementation|Synthesis, timing, on-board test|Planned|

## Running the simulation (Vivado)

1. **Create the project.** `File > New Project > RTL Project`, pick any target
part (it does not matter for simulation).
2. **Add design sources.** Add every file in `rtl/`. `riscv\_top` is the design top.
3. **Add the testbench.** `Add Sources > Add or create simulation sources`, add
`tb/riscv\_full\_tb.v`, then right-click `riscv\_full\_tb` and **Set as Top**.
4. **Make `program.hex` findable.** `$readmemh` resolves relative to the
simulator run folder, not your project. Either copy `sw/program.hex` into
`<project>.sim/sim\_1/behav/xsim/`, or put the full path in `instr\_mem.v`
**with forward slashes** (backslashes are treated as escape characters in
Verilog strings):

```verilog
   $readmemh("C:/path/to/sw/program.hex", mem);   // 'mem' = the array name in instr\_mem.v
   ```

5. **Run Behavioral Simulation.** The testbench prints its results at 1122 ns, and
Vivado's default run time is 1000 ns, so either type `run 500ns` in the Tcl
console or set **Settings > Simulation > xsim.simulate.runtime** to `-all`.
6. **Read the Tcl Console** (not the Messages tab). You should see 29 `PASS`
lines and `ALL 29 CHECKS PASSED`.

The code is plain Verilog and should also run on other simulators (for example
Icarus Verilog or Verilator), but only Vivado XSim has been used so far.

### Regenerating the test program

```
python3 scripts/gen\_tests.py
```

writes `program.hex`, `program\_m.hex` and `expected\_base.txt` /
`expected\_m.txt`, and prints the expected value of every result word. To add a
test, add instructions to `build()` in the script and rerun it. No toolchain is
needed.

## Known limitations

* Simulation only: not synthesized or tested on hardware.
* Data memory accesses are whole-word only. LB, LH, LBU, LHU, SB and SH are not
supported, so most compiler-generated C code will not run unmodified.
* No FENCE, ECALL, EBREAK, CSRs, exceptions or interrupts.
* The M extension has not been verified yet (see the coverage matrix).
* JALR does not clear bit 0 of the computed target as the specification
requires. This only matters for odd target addresses.
* Data memory is fixed at 256 words and is not initialized, so loading an
address that was never written returns `X`.
* Coverage is directed rather than exhaustive: one operand set per instruction,
no randomized or formal checking yet.

## Roadmap

* \[ ] Run `sw/program\_m.hex` and finish (or drop) the M extension.
* \[ ] Add LB / LH / LBU / LHU / SB / SH with byte enables.
* \[ ] Clear JALR bit 0; add unit testbenches for every module.
* \[ ] Corner-case and randomized tests against the reference model.
* \[ ] Synthesize and report timing and resource use.
* \[ ] 5-stage pipelined version (forwarding, load-use stall, branch flush),
reusing `program.hex` as the regression baseline.
* \[ ] Optional multicycle (FSM-controlled) version for comparison.
* \[ ] Real toolchain flow (`riscv-gcc`) once byte accesses are supported.

## Bring-up notes

Issues hit while getting the design running, kept here as a debugging reference:

|Symptom|Cause|Fix|
|-|-|-|
|`Module not found` at elaboration|Source file not in the compiled file set or module name mismatch|Add the file; match module names exactly|
|First instruction skipped|PC reset value was 4|Reset PC to 0|
|`instr = X`, `PC = X`|`program.hex` not loaded (backslashes in the path)|Forward slashes or copy the file into the run folder|
|`'memory' is not declared under prefix`|Wrong array name in a hierarchical reference|Use the array name declared in the module|
|No PASS / FAIL printed|Default 1000 ns run ended before the check at 1122 ns|`run 500ns` or runtime `-all`|

## License

MIT (add a `LICENSE` file before publishing).

## Credits

Author: \[DON JOSEPH JOSE]. Tools: Xilinx Vivado 2026.1 (XSim). Instruction encodings
follow the RISC-V Unprivileged ISA specification.

