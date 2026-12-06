
# UART Controller — Architecture

## 1. Design Overview

The UART Controller consists of a transmitter and receiver.

The transmitter converts parallel 8-bit data into a serial data stream.

The receiver detects the start bit, samples the incoming data bits, and reconstructs the original 8-bit data.

## 2. Block Diagram

                  +------------------+
                  |     uart_top     |
                  |                  |
 Parallel Data -->|    UART TX       |----> TX Serial
                  |                  |
                  |    UART RX       |<---- RX Serial
                  |                  |
                  +------------------+
                         |
                   Received Data
                   TX/RX Status

## 3. RTL Modules

### baud_generator.sv

Provides a standalone baud timing generator.

### uart_tx.sv

Implements UART transmission.

Main functions:

- Accepts parallel transmit data.
- Generates the start bit.
- Transmits eight data bits.
- Generates the stop bit.
- Provides busy and completion status.

The current transmitter uses an internal clock-cycle counter to determine bit timing.

### uart_rx.sv

Implements UART reception.

Main functions:

- Detects the start bit.
- Validates the start bit near its midpoint.
- Samples incoming data bits.
- Reconstructs the received byte.
- Generates a receive-valid indication.

### uart_top.sv

Integrates the UART transmitter and receiver.

## 4. UART Frame Format

+----------+-------------------+----------+
| Start Bit| 8 Data Bits       | Stop Bit |
+----------+-------------------+----------+
     0       LSB First            1

## 5. Verification

The testbench transmits multiple data patterns and checks whether the receiver reconstructs the transmitted data correctly.

The testbench uses a loopback connection to connect TX to RX.

Five test cases passed.

## 6. Design Concepts

- Asynchronous serial communication
- Baud-rate timing
- FSM design
- Start-bit detection
- Data sampling
- Serial-to-parallel conversion
- Parallel-to-serial conversion
