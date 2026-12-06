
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
- Read/write pointer management and wraparound
- Consecutive read operation support

## Architecture

The FIFO is divided into three RTL modules:

1. **FIFO Memory:** Stores data, with synchronous writes and a combinational read port.
2. **FIFO Control:** Manages read/write pointers, occupancy, and status flags.
3. **Synchronous FIFO:** Integrates the memory and control logic and provides the registered read-data output.

## Project Structure

03_Synchronous_FIFO/
├── README.md
├── docs/
│   └── architecture.md
├── rtl/
│   ├── fifo_control.sv
│   ├── fifo_memory.sv
│   └── sync_fifo.sv
└── testbench/
    ├── tb_sync_fifo.sv
    └── tb_fifo_back_to_back.sv

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave

## Simulation and Verification

### 1. Main FIFO Testbench

Compile:

iverilog -g2012 -s tb_sync_fifo -o fifo_test rtl\fifo_memory.sv rtl\fifo_control.sv rtl\sync_fifo.sv testbench\tb_sync_fifo.sv

Run:

vvp fifo_test

The main testbench checks:

- Reset state
- FIFO full condition
- Overflow protection
- FIFO data ordering
- FIFO empty condition
- Underflow protection

**Result: 9 checks passed.**

### 2. Back-to-Back Read Testbench

Compile:

iverilog -g2012 -s tb_fifo_back_to_back -o fifo_back_to_back_test rtl\fifo_memory.sv rtl\fifo_control.sv rtl\sync_fifo.sv testbench\tb_fifo_back_to_back.sv

Run:

vvp fifo_back_to_back_test

This additional test verifies consecutive FIFO reads on successive clock cycles and checks that the expected data is returned in order.

**Result: Consecutive FIFO read test passed.**

## Memory Implementation Note

The FIFO memory uses synchronous writes and a combinational read port. This implementation supports the registered FIFO output and consecutive-read behavior verified by the testbenches.

The combinational read style may affect inference of FPGA block RAM, depending on the target device and synthesis tool.

## Learning Outcomes

- FIFO architecture and operation
- Memory modeling in SystemVerilog
- Read and write pointer design
- Pointer wraparound
- Full and empty detection
- Overflow and underflow handling
- Occupancy management
- Sequential and combinational logic
- Functional verification
- Debugging consecutive-read timing behavior
