
# Synchronous FIFO

## Project Overview

This project implements a synchronous First-In First-Out (FIFO) buffer using SystemVerilog.

A FIFO stores data in the order it is received. The first data written is the first data read.

The design uses a memory block, read/write pointers, and FIFO control logic to manage data storage and retrieval.

## Features

- Synchronous FIFO operation
- 8-bit data width
- Configurable FIFO depth
- Default depth of 16 entries
- Read and write control
- Full and empty status flags
- Occupancy tracking
- Overflow protection
- Underflow protection
- Pointer management and wraparound

## Project Structure

03_Synchronous_FIFO/
│
├── README.md
├── docs/
│   └── architecture.md
├── rtl/
│   ├── fifo_control.sv
│   ├── fifo_memory.sv
│   └── sync_fifo.sv
└── testbench/
    └── tb_sync_fifo.sv

## Architecture

The FIFO is divided into three RTL modules:

1. FIFO Memory: Stores the data.
2. FIFO Control: Manages pointers, occupancy, and status.
3. Synchronous FIFO: Integrates memory and control logic.

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave

## Simulation

Compile:

iverilog -g2012 -s tb_sync_fifo -o fifo_test rtl\fifo_memory.sv rtl\fifo_control.sv rtl\sync_fifo.sv testbench\tb_sync_fifo.sv

Run:

vvp fifo_test

Open waveform:

gtkwave sync_fifo.vcd

## Verification Results

The testbench verifies:

- Reset state
- FIFO full condition
- Overflow protection
- FIFO data ordering
- FIFO empty condition
- Underflow protection

All nine FIFO simulation checks passed in the local development environment.

## Learning Outcomes

- FIFO architecture
- Memory modeling
- Read and write pointer design
- Pointer wraparound
- Full and empty detection
- Occupancy management
- Synchronous sequential logic
- Functional verification
