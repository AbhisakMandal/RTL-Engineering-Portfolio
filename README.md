
# RTL Engineering Portfolio

## Overview

This repository contains five RTL design projects developed using Verilog/SystemVerilog.

The projects demonstrate fundamental digital design concepts, RTL coding, peripheral communication protocols, FIFO architecture, and SoC subsystem integration.

All projects were simulated using Icarus Verilog and their waveforms were inspected using GTKWave.

## Projects

### 1. ALU + Register File

A basic datapath implementation combining an Arithmetic Logic Unit and Register File.

**Key Concepts:**
- Arithmetic and logical operations
- Register read/write operations
- Datapath integration
- Combinational and sequential logic

[View Project 1](./01_ALU_Register_File/)

### 2. UART Controller

An 8-bit UART transmitter and receiver supporting configurable clock frequency and baud rate.

**Key Concepts:**
- Serial communication
- Transmitter and receiver
- Baud-rate timing
- Start and stop bit handling
- Serial data sampling

[View Project 2](./02_UART_Controller/)

### 3. Synchronous FIFO

A synchronous FIFO buffer with memory, read/write pointers, occupancy tracking, and full/empty detection.

**Key Concepts:**
- FIFO architecture
- Memory modeling
- Pointer management
- Overflow and underflow protection
- Status generation

[View Project 3](./03_Synchronous_FIFO/)

### 4. SPI Master

An 8-bit SPI Master supporting Mode 0, MSB-first data transfer, and configurable clock division.

**Key Concepts:**
- SPI communication
- Clock generation
- MOSI and MISO
- Chip-select control
- Serial data transfer

[View Project 4](./04_SPI_Master/)

### 5. Mini SoC Peripheral Subsystem

An integrated peripheral subsystem connecting UART, FIFO, and SPI controllers through a simple APB-style register interface.

**Key Concepts:**
- SoC subsystem architecture
- Address decoding
- Peripheral interconnect
- Memory-mapped registers
- RTL module reuse
- System-level verification

[View Project 5](./05_Mini_SoC_Subsystem/)

## Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| Verilog / SystemVerilog | RTL design |
| Icarus Verilog | RTL simulation |
| GTKWave | Waveform analysis |
| Yosys | RTL synthesis and design exploration |
| Verilator | RTL linting and verification exploration |
| Git | Version control |
| GitHub | Source code hosting |

## Repository Structure

RTL_Engineering_Portfolio/
│
├── README.md
│
├── 01_ALU_Register_File/
├── 02_UART_Controller/
├── 03_Synchronous_FIFO/
├── 04_SPI_Master/
└── 05_Mini_SoC_Subsystem/

Each project contains:

- RTL source files
- Testbench
- Project README
- Architecture documentation

## Verification Summary

| Project | Simulation Result |
|---|---|
| ALU + Register File | Completed successfully |
| UART Controller | 5/5 tests passed |
| Synchronous FIFO | 9/9 tests passed |
| SPI Master | 5/5 tests passed |
| Mini SoC Subsystem | 6/6 tests passed |

## Objectives

The main objectives of this portfolio are:

- Develop practical RTL design skills.
- Understand digital hardware architecture.
- Implement communication protocols.
- Design reusable and modular RTL.
- Develop simulation and debugging skills.
- Understand peripheral subsystem integration.
