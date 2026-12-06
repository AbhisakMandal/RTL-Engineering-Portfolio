
# ALU + Register File

## Project Overview

This project implements a basic processor datapath consisting of an Arithmetic Logic Unit (ALU) and a Register File using SystemVerilog.

The ALU performs arithmetic, logical, comparison, and shift operations. The Register File stores operands and provides data to the ALU.

The project demonstrates fundamental RTL design concepts, combinational logic, sequential logic, register operations, and simulation-based verification.

## Features

- Arithmetic operations: Addition and subtraction
- Logical operations: AND, OR, XOR, and NOT
- Shift operations
- Comparison operations
- Register file read and write operations
- ALU result generation
- Carry and status handling
- SystemVerilog implementation
- Testbench-based functional verification

## Project Structure

01_ALU_Register_File/
│
├── README.md
├── docs/
│   └── architecture.md
├── rtl/
│   ├── alu.sv
│   ├── register_file.sv
│   └── alu_top.sv
└── testbench/
    └── tb_alu_top.sv


## Architecture

The design consists of three main RTL modules:

1. ALU: Performs arithmetic and logical operations.
2. Register File: Stores and supplies operands.
3. ALU Top: Integrates the ALU and Register File.

Refer to `docs/architecture.md` for the architecture description.

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave
- Windows PowerShell

## Simulation

Compile the design:

iverilog -g2012 -s tb_alu_top -o alu_test rtl\alu.sv rtl\register_file.sv rtl\alu_top.sv testbench\tb_alu_top.sv

Run simulation:

vvp alu_test

Open the waveform:

gtkwave alu_register_file.vcd

## Verification

The testbench checks the ALU operations and Register File functionality.

Simulation completed successfully in the local development environment.

## Learning Outcomes

- Combinational and sequential RTL design
- Arithmetic and logical datapath implementation
- Register storage and read/write operations
- SystemVerilog coding
- Functional simulation and waveform analysis
