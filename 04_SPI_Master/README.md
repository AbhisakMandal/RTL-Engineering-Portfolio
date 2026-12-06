
# SPI Master

## Project Overview

This project implements an SPI Master Controller using SystemVerilog.

SPI (Serial Peripheral Interface) is a synchronous serial communication protocol used to exchange data between a master device and peripheral devices.

The design implements an 8-bit SPI transfer using Mode 0, MSB-first transmission, and a configurable clock divider.

## Features

- SPI Master controller
- SPI Mode 0
- 8-bit data transfer
- MSB-first transmission
- Configurable SPI clock divider
- MOSI output
- MISO input
- SPI clock generation
- Chip-select control
- Busy and transfer-complete status
- Loopback simulation testing

## Project Structure

04_SPI_Master/
│
├── README.md
├── docs/
│   └── architecture.md
├── rtl/
│   ├── spi_clock_gen.sv
│   ├── spi_controller.sv
│   └── spi_master.sv
└── testbench/
    └── tb_spi_master.sv

## Architecture

The design consists of:

1. SPI Clock Generator
2. SPI Controller
3. SPI Master Top Module

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave

## Simulation

Compile:

iverilog -g2012 -s tb_spi_master -o spi_test rtl\spi_clock_gen.sv rtl\spi_controller.sv rtl\spi_master.sv testbench\tb_spi_master.sv

Run:

vvp spi_test

Open waveform:

gtkwave spi_master.vcd

## Verification Results

The testbench checks the following transmitted patterns:

- A5
- 3C
- F0
- 00
- FF

All five SPI loopback simulation tests passed in the local development environment.

Note: Loopback verification checks the RTL transfer path. It does not constitute physical peripheral interoperability testing.

## Learning Outcomes

- SPI protocol fundamentals
- Serial clock generation
- FSM-based controller design
- MSB-first data transmission
- MOSI and MISO handling
- Chip-select control
- Serial data reception
- Functional simulation
