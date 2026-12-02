<div align="center">

# VLSI Design & FPGA Implementation Portfolio

**Synthesizable RTL Architectures, Self-Checking Verification & Xilinx FPGA Implementations**

[![HDL](https://img.shields.io/badge/HDL-Verilog%20%7C%20SystemVerilog-007ACC?style=for-the-badge)](#)
[![EDA](https://img.shields.io/badge/Toolchain-AMD%20Vivado%202025.2-E95420?style=for-the-badge)](#)
[![FPGA](https://img.shields.io/badge/Target-Xilinx%20Zynq--7020%20(PYNQ--Z2)-B71C1C?style=for-the-badge)](#)
[![Verification](https://img.shields.io/badge/Simulation-Vivado%20XSim-2E7D32?style=for-the-badge)](#)

[Featured Projects](#featured-projects) • [RTL-to-FPGA Workflow](#rtl-to-fpga-engineering-workflow) • [Tools & Platforms](#tools--platforms) • [Author](#author)

</div>

---

## Overview

This repository curates production-style **Digital Design and VLSI Hardware Projects** focused on high-throughput on-chip interconnects, memory buffering, and FPGA prototyping. Each module is written in synthesizable **Verilog / SystemVerilog**, validated using self-checking **Vivado XSim** testbenches, and constrained for **Xilinx 7-Series FPGA** implementation.

---

## Featured Projects

| Project Directory | Architecture & Protocol | Key Engineering Highlights | Verification & Target |
| :--- | :--- | :--- | :--- |
| **[`Synchronous-FIFO-Implementation-Using-Verilog`](./Synchronous-FIFO-Implementation-Using-Verilog)** | **FWFT Synchronous FIFO Buffer**<br>*(Circular Buffer / LUTRAM)* | • **0-cycle read latency** via combinational First-Word Fall-Through<br>• Lookahead gating sustains **1 word/cycle** even when `full == 1`<br>• Parameterizable `DATA_SIZE` & `ADDR_SPACE_EXP` with 5-bit occupancy counter | • Self-checking XSim TB (`0` errors)<br>• **PYNQ-Z2 (`xc7z020clg400-1`) @ 125 MHz**<br>• Full bitstream (`fifo.bit`) generated |
| **[`AXI4-Master-with-Burst-Transfer-Support`](./AXI4-Master-with-Burst-Transfer-Support)** | **AMBA AXI4 Memory-Mapped Master**<br>*(5-Channel Burst Engine)* | • Full `INCR` burst read (`AR`/`R`) and write (`AW`/`W`/`B`) transactions<br>• Independent `VALID`/`READY` handshakes with `WLAST`/`RLAST` tracking<br>• Parameterizable address/data widths and programmable burst lengths | • Cycle-accurate XSim bus simulation<br>• Protocol compliance & burst integrity checks<br>• Synthesizable for Zynq PS-PL interconnects |

---

## RTL-to-FPGA Engineering Workflow

Every project in this repository follows a structured hardware design and sign-off methodology:

```text
┌───────────────────┐     ┌──────────────────────┐     ┌───────────────────────┐     ┌────────────────────┐
│  1. RTL Design    │────▶│  2. Verification     │────▶│  3. Synthesis & STA   │────▶│  4. FPGA Bitstream │
│                   │     │                      │     │                       │     │                    │
│ • Parameterized   │     │ • Self-checking TB   │     │ • Vivado Synthesis    │     │ • XDC Pin & Clock  │
│   Verilog RTL     │     │ • Corner-case tests  │     │ • LUTRAM / FF mapping │     │   Constraints      │
│ • Clean FSMs &    │     │ • XSim waveform      │     │ • Setup/Hold timing   │     │ • Place & Route    │
│   handshakes      │     │   sign-off           │     │   closure             │     │ • .bit generation  │
└───────────────────┘     └──────────────────────┘     └───────────────────────┘     └────────────────────┘
