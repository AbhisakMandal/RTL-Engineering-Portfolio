
# SPI Master — Architecture

## 1. Design Overview

The SPI Master controls synchronous serial data transfer.

It generates the SPI clock, selects the peripheral using chip select, transmits data through MOSI, and receives data through MISO.

The implementation uses SPI Mode 0 with 8-bit, MSB-first transfers.

## 2. Block Diagram

          +-----------------------+
          |      SPI Master       |
          |                       |
          |  +-----------------+  |
          |  | SPI Clock Gen   |  |
          |  +-----------------+  |
          |          |            |
          |  +-----------------+  |
 TX Data ->|  | SPI Controller |----> MOSI
          |  |                 |<---- MISO
          |  +-----------------+  |
          |          |            |
          +----------+------------+
                     |
               SPI SCLK
               SPI CS_N

## 3. RTL Modules

### spi_clock_gen.sv

Generates the divided SPI clock used during data transfers.

### spi_controller.sv

Controls the transfer sequence, data shifting, and receive sampling.

### spi_master.sv

Integrates the clock generator and SPI controller and exposes the external SPI interface.

## 4. SPI Mode

The design uses SPI Mode 0:

- CPOL = 0
- CPHA = 0
- Clock idle level is LOW.
- Data is sampled on the rising clock edge.
- Data changes on the falling clock edge.

## 5. Data Transfer

1. The master receives an 8-bit transmit word.
2. Chip select is asserted.
3. The SPI clock begins toggling.
4. Data is transmitted MSB first through MOSI.
5. Incoming data is sampled through MISO.
6. The transfer completes and chip select is released.

## 6. Verification

The testbench connects MOSI to MISO for loopback verification.

It checks five data patterns and compares the received data with the transmitted data.

All five simulation tests passed.

## 7. Design Concepts

- SPI protocol
- Clock division
- Clock polarity and phase
- Shift registers
- Serial data sampling
- FSM-based control
- Chip-select management
