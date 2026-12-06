
# Mini SoC Subsystem

## Project Overview

This project implements a simplified System-on-Chip (SoC) peripheral subsystem using SystemVerilog.

It integrates three peripheral controllers:

- UART Controller
- Synchronous FIFO
- SPI Master

The peripherals are connected through a simple APB-style register interface.

An address decoder selects the target peripheral, while an interconnect routes read data and status signals back to the bus.

This project demonstrates RTL integration, memory-mapped peripheral access, address decoding, and subsystem-level verification.

## Features

- APB-style peripheral interface
- Address decoder
- Peripheral interconnect
- UART peripheral integration
- FIFO peripheral integration
- SPI peripheral integration
- Memory-mapped register access
- Scratch register
- SoC identification register
- Peripheral status registers
- UART loopback testing
- SPI loopback testing
- FIFO read/write testing

## Address Map

| Address Range | Peripheral |
|---|---|
| 0x00–0x0F | UART |
| 0x10–0x1F | FIFO |
| 0x20–0x2F | SPI |
| 0x30–0x3F | System Registers |

### UART Registers

| Address | Function |
|---|---|
| 0x00 | TX data |
| 0x04 | RX data |
| 0x08 | UART status |

### FIFO Registers

| Address | Function |
|---|---|
| 0x10 | FIFO write data |
| 0x14 | FIFO read data |
| 0x18 | FIFO status |
| 0x1C | FIFO occupancy |

### SPI Registers

| Address | Function |
|---|---|
| 0x20 | SPI transmit data |
| 0x24 | SPI received data |
| 0x28 | SPI status |

### System Registers

| Address | Function |
|---|---|
| 0x30 | Scratch register |
| 0x34 | SoC identification |

## Project Structure

05_Mini_SoC_Subsystem/
│
├── README.md
├── docs/
│   └── architecture.md
├── rtl/
│   ├── address_decoder.sv
│   ├── apb_interconnect.sv
│   ├── apb_registers.sv
│   ├── fifo_peripheral.sv
│   ├── mini_soc_top.sv
│   ├── spi_peripheral.sv
│   └── uart_peripheral.sv
└── testbench/
    └── tb_mini_soc.sv

## Dependencies

The design reuses RTL modules from the previous portfolio projects:

- UART modules from Project 2
- FIFO modules from Project 3
- SPI modules from Project 4

Keep the five project folders together in the same master directory when compiling.

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave

## Simulation

Compile from the Project 5 folder:

iverilog -g2012 -s tb_mini_soc -o mini_soc_test `
  ..\02_UART_Controller\rtl\uart_tx.sv `
  ..\02_UART_Controller\rtl\uart_rx.sv `
  ..\02_UART_Controller\rtl\uart_top.sv `
  ..\03_Synchronous_FIFO\rtl\fifo_memory.sv `
  ..\03_Synchronous_FIFO\rtl\fifo_control.sv `
  ..\03_Synchronous_FIFO\rtl\sync_fifo.sv `
  ..\04_SPI_Master\rtl\spi_clock_gen.sv `
  ..\04_SPI_Master\rtl\spi_controller.sv `
  ..\04_SPI_Master\rtl\spi_master.sv `
  rtl\address_decoder.sv `
  rtl\apb_interconnect.sv `
  rtl\apb_registers.sv `
  rtl\uart_peripheral.sv `
  rtl\fifo_peripheral.sv `
  rtl\spi_peripheral.sv `
  rtl\mini_soc_top.sv `
  testbench\tb_mini_soc.sv

Run simulation:

vvp mini_soc_test

Open waveform:

gtkwave mini_soc.vcd

## Verification Results

The integration testbench checks:

1. APB scratch register
2. SoC identification register
3. FIFO first data
4. FIFO second data
5. UART loopback
6. SPI loopback

All six integration simulation tests passed in the local development environment.

## Learning Outcomes

- SoC subsystem architecture
- APB-style bus transactions
- Address decoding
- Memory-mapped registers
- Peripheral integration
- RTL module reuse
- System-level verification
- Bus read and write operations
