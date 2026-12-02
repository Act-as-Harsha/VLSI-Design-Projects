<div align="center">

# Synchronous FIFO Memory Controller (FWFT)

**Parameterizable First-Word Fall-Through Buffer in Verilog HDL • Xilinx PYNQ-Z2 (`xc7z020clg400-1`) @ 125 MHz**

[![Language](https://img.shields.io/badge/HDL-Verilog--2001-007ACC?style=for-the-badge)](#)
[![Toolchain](https://img.shields.io/badge/Vivado-2025.2-E95420?style=for-the-badge)](#)
[![FPGA](https://img.shields.io/badge/Board-PYNQ--Z2%20(Zynq--7020)-B71C1C?style=for-the-badge)](#)
[![Clock](https://img.shields.io/badge/Clock-125%20MHz-2E7D32?style=for-the-badge)](#)
[![Status](https://img.shields.io/badge/XSim-0%20Errors-1565C0?style=for-the-badge)](#)

[Overview](#overview) • [Architecture](#architecture) • [Instantiation](#rtl-instantiation) • [Pin Mapping](#pynq-z2-hardware-pin-mapping) • [Verification](#verification--simulation) • [Quick Start](#quick-start)

</div>

---

## Overview

A synthesizable, parameterizable **Synchronous First-In, First-Out (FIFO) Memory Controller** written in Verilog HDL and implemented on the **TUL PYNQ-Z2 (`xc7z020clg400-1`)** FPGA at **125 MHz**.

Built for single-clock-domain rate matching and burst buffering, the architecture pairs **Distributed RAM (`LUTRAM`)** storage with **First-Word Fall-Through (FWFT)** asynchronous read logic (**0-cycle read latency**) and lookahead acceptance gating that sustains **1 word/cycle throughput** even when the buffer is completely full.

### Technical Specifications

| Parameter | Specification |
| :--- | :--- |
| **Architecture** | Circular Buffer Synchronous FIFO with FWFT Read Path |
| **Data Width / Depth** | Parameterizable (`DATA_SIZE = 3` bits, `ADDR_SPACE_EXP = 4` → `16` words) |
| **Read Latency** | **0 Clock Cycles** (combinational `read_data_out = memory[read_ptr]`) |
| **Peak Throughput** | **125 Mwords/s** @ 125 MHz (`8.000 ns` clock period) |
| **FPGA Memory Primitive** | Distributed RAM (`LUTRAM` via `(* ram_style = "distributed" *)`) |
| **Target Device** | Xilinx Zynq-7020 (`xc7z020clg400-1` — PYNQ-Z2) |
| **EDA Toolchain** | AMD Vivado Design Suite & XSim 2025.2 |

---

## Architecture

```text
                      ┌────────────────────────────────────────────────────────┐
                      │              Synchronous FIFO Core (fifo)              │
                      │                                                        │
 write_data_in [2:0] ─┼───────────────────────▶┌───────────────────────┐       │
                      │                        │   Distributed RAM     │       │
 write_to_fifo ───────┼──▶┌───────────────┐    │     memory      ├───────┼─▶ read_data_out [2:0]
                      │   │  Lookahead    ├───▶│   (16 × DATA_SIZE)    │       │   (FWFT: 0-Cycle Read)
 read_from_fifo ──────┼──▶│  Acceptance   │    └───────────────────────┘       │
                      │   │    & 5-Bit    │          ▲           ▲             │
 clk (125 MHz) ───────┼──▶│   Occupancy   │          │           │             │
                      │   │    Counter    │    ┌─────┴───┐   ┌───┴─────┐       │
 reset ───────────────┼──▶│  count [4:0]  │    │write_ptr│   │read_ptr │       │
                      │   └───────┬───────┘    └─────────┘   └─────────┘       │
                      │           │                                            │
                      │           ├────────────────────────────────────────────┼─▶ empty (count == 0)
                      │           └────────────────────────────────────────────┼─▶ full  (count == 16)
                      └────────────────────────────────────────────────────────┘
