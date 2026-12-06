
# Synchronous FIFO — Architecture

## 1. Design Overview

The Synchronous FIFO stores data using a memory array and manages read/write operations using control logic.

All FIFO operations are synchronized to a common clock.

The FIFO tracks the number of stored entries and generates full and empty status flags.

## 2. Block Diagram

       Write Data                  Read Data
           |                           ^
           v                           |
    +--------------------------------------+
    |           Synchronous FIFO           |
    |                                      |
    |   +------------------------------+   |
    |   |         FIFO Memory          |   |
    |   +------------------------------+   |
    |                  ^                   |
    |                  |                   |
    |   +------------------------------+   |
    |   |         FIFO Control         |   |
    |   |                              |   |
    |   | Read Pointer                 |   |
    |   | Write Pointer                |   |
    |   | Occupancy                    |   |
    |   | Full / Empty                 |   |
    |   +------------------------------+   |
    +--------------------------------------+

## 3. RTL Modules

### fifo_memory.sv

Implements the FIFO storage memory and read-data output.

### fifo_control.sv

Manages:

- Read pointer
- Write pointer
- FIFO occupancy
- Full flag
- Empty flag
- Overflow indication
- Underflow indication

### sync_fifo.sv

Integrates the FIFO memory and control modules.

It coordinates accepted read and write operations.

## 4. FIFO Operation

### Write Operation

When write_enable is asserted and the FIFO is not full, the input data is stored in memory.

The write pointer advances.

### Read Operation

When read_enable is asserted and the FIFO is not empty, data is read from memory.

The read pointer advances.

### Full Condition

The FIFO asserts full when its storage capacity is reached.

### Empty Condition

The FIFO asserts empty when no valid entries remain.

## 5. Verification

The testbench uses a smaller FIFO configuration to verify boundary conditions and data ordering.

Nine simulation checks passed, including full, empty, overflow, underflow, and data-read tests.

## 6. Design Concepts

- Synchronous memory
- FIFO pointers
- Pointer wraparound
- Occupancy counters
- Full and empty detection
- Overflow and underflow protection
- Sequential RTL design
