# Complete RTL-to-GDSII ASIC Flow (Sky130 / OpenLane + Yosys Synthesis)

**Project 09 of the Advanced VLSI Engineering Portfolio 2027**

A reproducible open-source ASIC implementation flow targeting a registered **32-bit RISC ALU (`alu32.v`)** using **Verilator**, **Yosys**, **Icarus Verilog**, and **OpenLane / Sky130** (`openlane/config.json`, `constraints/alu32.sdc`).

## Flow Stages & Honest Execution Status

| Stage | Tool | Status in CI | Notes |
| :--- | :--- | :--- | :--- |
| 1. RTL Lint | Verilator | **Executed & Passed** | `verilator --lint-only -Wall rtl/alu32.v` |
| 2. RTL Simulation | Icarus Verilog | **Executed & Passed** | Functional verification of `rtl/alu32.v` |
| 3. Synthesis & Mapping | Yosys + ABC | **Executed & Passed** | `yosys -s scripts/run_yosys_synth.ys` produces `alu32_synth.v` & cell `stat` |
| 4. Floorplan -> P&R -> CTS -> STA -> DRC/LVS -> GDSII | OpenLane (`OpenROAD`, `Magic`, `Netgen`, `KLayout`) + `sky130A` | **Reproducible Config Provided (Not Run in CI)** | Requires OpenLane + Sky130 PDK container (`bash scripts/run_openlane.sh`); no synthetic P&R/DRC/LVS numbers are claimed |

## License
MIT — see [LICENSE](LICENSE).
