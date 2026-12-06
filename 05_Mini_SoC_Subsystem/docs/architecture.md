
# Mini SoC Peripheral Subsystem — Architecture

## 1. Design Overview

The Mini SoC Peripheral Subsystem integrates UART, FIFO, and SPI controllers using a simple APB-style peripheral interface.

The subsystem contains an address decoder, peripheral interconnect, system registers, and three peripheral modules.

The top-level module connects all components and exposes the peripheral interfaces.

## 2. Top-Level Architecture

                  APB-STYLE INTERFACE
                PADDR, PWDATA, PWRITE
                  PSEL, PENABLE
                         |
                         v
               +-------------------+
               |  Address Decoder  |
               +-------------------+
                         |
          +--------------+--------------+
          |              |              |
          v              v              v
    +-----------+  +-----------+  +-----------+
    |   UART    |  |   FIFO    |  |    SPI    |
    | Peripheral|  | Peripheral|  | Peripheral|
    +-----------+  +-----------+  +-----------+
          |              |              |
          v              v              v
     UART Engine     FIFO Engine    SPI Master
          |              |              |
          +--------------+--------------+
                         |
                         v
                +-------------------+
                | APB Interconnect  |
                +-------------------+
                         |
                         v
                PRDATA, PREADY,
                   PSLVERR

## 3. RTL Modules

### address_decoder.sv

Decodes the peripheral address and generates selection signals for UART, FIFO, SPI, and system registers.

### apb_interconnect.sv

Selects the read data, ready, and error signals from the selected peripheral.

### apb_registers.sv

Implements the system scratch register and SoC identification register.

### uart_peripheral.sv

Provides memory-mapped access to the UART controller.

### fifo_peripheral.sv

Provides memory-mapped access to FIFO write, read, and status operations.

### spi_peripheral.sv

Provides memory-mapped access to the SPI Master.

### mini_soc_top.sv

Integrates the complete peripheral subsystem.

## 4. Address Decoding

The address decoder uses the upper four address bits to select the target peripheral.

| Address Range | Selection |
|---|---|
| 0x00–0x0F | UART |
| 0x10–0x1F | FIFO |
| 0x20–0x2F | SPI |
| 0x30–0x3F | System Registers |

## 5. Data Flow

### Write Transaction

1. The bus master selects a peripheral.
2. The address decoder identifies the target.
3. The selected peripheral receives the write data.
4. The peripheral performs the requested operation.

### Read Transaction

1. The bus master selects a peripheral.
2. The address decoder identifies the target.
3. The selected peripheral generates read data.
4. The interconnect routes the selected read data to PRDATA.

## 6. Peripheral Integration

The subsystem reuses the UART, FIFO, and SPI RTL modules developed in Projects 2, 3, and 4.

This demonstrates hierarchical design and RTL module reuse.

## 7. Verification

The integration testbench verifies:

- System register access
- FIFO write and read operations
- UART loopback transmission and reception
- SPI loopback transmission and reception

All six integration tests passed in simulation.

## 8. Design Concepts

- SoC architecture
- Peripheral subsystem integration
- APB-style bus interface
- Address decoding
- Memory-mapped registers
- RTL hierarchy
- Peripheral communication
- System-level verification
