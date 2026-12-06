
# UART Controller

## Project Overview

This project implements a UART transmitter and receiver using SystemVerilog.

UART is an asynchronous serial communication protocol commonly used for communication between embedded systems, microcontrollers, and peripheral devices.

The design supports serial transmission and reception of 8-bit data.

## Features

- UART transmitter
- UART receiver
- Configurable clock frequency
- Configurable baud rate
- Start-bit detection
- Serial data transmission
- Serial data reception
- Receive-valid indication
- Transmitter busy and completion indications
- Loopback simulation testing

## Project Structure

02_UART_Controller/
│
├── README.md
├── docs/
│   └── architecture.md
├── rtl/
│   ├── baud_generator.sv
│   ├── uart_tx.sv
│   ├── uart_rx.sv
│   └── uart_top.sv
└── testbench/
    └── tb_uart_top.sv

## Architecture

The design consists of a transmitter, receiver, and top-level integration module.

The baud generator is included as a standalone RTL module. The current transmitter uses its internal clock-cycle counter for bit timing.

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave

## Simulation

Compile:

iverilog -g2012 -s tb_uart_top -o uart_test rtl\baud_generator.sv rtl\uart_tx.sv rtl\uart_rx.sv rtl\uart_top.sv testbench\tb_uart_top.sv

Run:

vvp uart_test

Open waveform:

gtkwave uart_top.vcd

## Verification Results

The testbench verifies five data patterns:

- A5
- 3C
- F0
- 00
- FF

All five UART simulation tests passed in the local development environment.

## Learning Outcomes

- UART serial communication
- Transmitter and receiver design
- Baud-rate timing
- FSM-based RTL design
- Serial data sampling
- Testbench development
- Waveform analysis
