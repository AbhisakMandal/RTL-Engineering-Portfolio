
# ALU + Register File — Architecture

## 1. Design Overview

The design combines a Register File and an Arithmetic Logic Unit to form a simple datapath.

The Register File supplies operands to the ALU. The ALU performs the operation selected by its control input and produces the result and associated status information.

## 2. Block Diagram


           +------------------+
           |   Register File  |
           |                  |
           | Read Port A      |
           | Read Port B      |
           | Write Port       |
           +--------+---------+
                    |
             Operand A, B
                    |
                    v
           +------------------+
           |       ALU        |
           |                  |
           | Arithmetic       |
           | Logical           |
           | Shift             |
           | Comparison        |
           +--------+---------+
                    |
                    v
              ALU Result
                    |
                    v
           Register File Write


## 3. RTL Modules

### alu.sv

Implements the ALU operations, including:

- Addition
- Subtraction
- AND
- OR
- XOR
- NOT
- Shift operations
- Unsigned comparison
- Equality comparison

### register_file.sv

Implements storage for operands and provides read and write functionality.

### alu_top.sv

Integrates the Register File and ALU and connects the datapath signals.

## 4. Data Flow

1. Operands are selected from the Register File.
2. The ALU receives the operands.
3. The operation control selects the required ALU function.
4. The ALU generates the result.
5. The result can be written back into the Register File.

## 5. Verification

The testbench `tb_alu_top.sv` verifies the integrated datapath.

The simulation waveform can be inspected using GTKWave.

## 6. Design Concepts

- Combinational logic
- Sequential logic
- Register storage
- Arithmetic datapaths
- ALU control signals
- Result writeback
- Functional verification
