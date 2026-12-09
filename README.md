# Complete RTL-to-GDSII ASIC Flow (Sky130 / OpenLane + Yosys Synthesis)

## 1. Project Overview
A reproducible open-source ASIC implementation flow targeting a registered **32-bit RISC ALU (`alu32.v`)** using **Verilator**, **Icarus Verilog**, **Yosys + ABC**, and **OpenLane / Sky130** (`openlane/config.json`, `constraints/alu32.sdc`).

## 2. Problem Statement
Bridging RTL design to physical silicon requires a reproducible, automated pipeline from lint and functional verification through logic synthesis, timing constraints (SDC), floorplanning, placement, CTS, routing, STA, and DRC/LVS signoff.

## 3. Architecture
- **`rtl/alu32.v`:** Registered 32-bit 8-operation ALU (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SLT`) with `zero` flag.
- **Synthesis Flow (`scripts/run_yosys_synth.ys`):** `read_verilog` → `hierarchy` → `proc; opt; fsm; opt` → `techmap` → `abc -g AND,OR,XOR,NAND,NOR` → `stat` → `write_verilog`.
- **OpenLane Config (`openlane/config.json`):** Targets `sky130A`, `10.0 ns` clock period (`100 MHz`), `120 × 120 µm` die area, `60%` target density.

## 4. Block Diagram

```mermaid
flowchart LR
    RTL["rtl/alu32.v"] --> LINT["Verilator Lint & iverilog Sim"]
    LINT --> YOSYS["Yosys + ABC Synthesis (alu32_synth.v)"]
    YOSYS --> OL["OpenLane / Sky130 Config (Floorplan -> P&R -> GDSII)"]
```

## 5. RTL Module Descriptions
- `rtl/alu32.v` — Synthesizable registered 32-bit ALU.
- `constraints/alu32.sdc` — 100 MHz clock and 2.0 ns I/O delay constraints.
- `openlane/config.json` — OpenLane Sky130 physical implementation configuration.

## 6. Design Methodology
- Registered outputs for clean timing boundaries, standard SDC timing constraints, and Verilator `-Wall` clean RTL.

## 7. Verification Methodology
- Pre-synthesis functional verification (`tb/tb_alu32.v`) checking arithmetic, logic, signed comparison, and `zero` flag behavior, followed by Yosys synthesis and netlist statistics.

## 8. Test Scenarios
- Directed `ADD`, `SUB` (zero flag), `AND`, `XOR`, and signed `SLT` (`-5 < 3`) tests.

## 9. Simulation & Synthesis Instructions

```bash
verilator --lint-only -Wall rtl/alu32.v
iverilog -g2012 -Wall -o sim_rtl.vvp rtl/alu32.v tb/tb_alu32.v && vvp sim_rtl.vvp
yosys -s scripts/run_yosys_synth.ys
# Full physical P&R (requires OpenLane + sky130A PDK container):
bash scripts/run_openlane.sh
```

## 10. Actual Results
- **Verilator Lint:** 0 warnings/errors.
- **RTL Simulation:** `ALL ALU32 ASIC FLOW TESTS PASSED`.
- **Yosys `0.52` Synthesis (`stat`):** `1,580` total cells (`425` `$_AND_`, `32` `$_DFF_PN0_`, `1` `$_DFF_PN1_`, `757` `$_NAND_`, `57` `$_NOR_`, `37` `$_NOT_`, `205` `$_OR_`, `66` `$_XOR_`), `1,523` wires (`1,650` wire bits).

## Simulation Waveforms

![32-Bit ALU RTL Simulation Waveform](docs/waveforms/alu32_rtl_simulation.png)

*Captured from genuine Icarus Verilog behavioral RTL simulation (`tb_alu32.vcd`, `0.0–90.0 ns` window):*
- **Opcode Execution & Flags:** After `rst_n` release (`20 ns`), `alu_op[3:0]` drives `0x0` (`15 + 27 = 0x2A`, `zero = 0`), `0x1` (`50 - 50 = 0x0`, `zero = 1`), `0x2` (`0xF0F000FF & 0x0FF00F0F = 0x00F0000F`, `zero = 0`), `0x4` (`~0xAAAA5555 = 0x5555AAAA`, `zero = 0`), and `0x7` (`-5 < 3 = 0x1`, `zero = 0`).
- *Note: This waveform represents behavioral RTL simulation of `alu32` prior to synthesis, not physical ASIC implementation or post-layout timing.*

## 11. Known Limitations
- **Physical P&R / GDSII Status:** OpenLane (`OpenROAD`, `Magic`, `Netgen`, `KLayout`) and the `sky130A` PDK are not installed in the Ubuntu GitHub Actions runner; therefore, **Stages 1–3 (Lint, Simulation, Yosys Synthesis) are executed and verified in CI**, while **Stage 4 (P&R → GDSII → DRC/LVS)** is provided as a reproducible configuration (`openlane/config.json`) with **no fabricated area, timing, DRC, or LVS results**.

## 12. Future Improvements
- Run `scripts/run_openlane.sh` inside the OpenLane Docker container locally to archive real `sky130A` GDSII, STA, DRC, and LVS reports.

## 13. Tools and Versions
- **Verilator:** `5.032`
- **Icarus Verilog:** `-g2012 -Wall`
- **Yosys:** `0.52`

## 14. License
MIT — see [LICENSE](LICENSE).
