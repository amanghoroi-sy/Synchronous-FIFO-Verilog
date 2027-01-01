# Synchronous-FIFO-Verilog

A 16-entry, 8-bit synchronous FIFO (First-In, First-Out) implemented in Verilog HDL. The design uses a shared clock for read and write operations, with full and empty detection, overflow and underflow protection.

# Features

1. 16-entry FIFO depth
2. 8-bit data width
3. Synchronous read and write operations
4. 4-bit read and write pointers
5. 5-bit occupancy counter
6. Full and empty status flags
7. Active-low asynchronous reset
8. Overflow and underflow protection
9. Simultaneous read and write support

# Operations

1. Write: Data is stored when write_en is high and the FIFO is not full.
2. Read: Data is transferred to data_out when read_en is high and the FIFO is not empty.
3. Full: Asserted when the FIFO contains 16 entries.
4. Empty: Asserted when the FIFO contains zero entries.
5. Simultaneous read/write: Both operations are accepted when the FIFO is neither full nor empty. The occupancy count remains unchanged.
6. Overflow protection: Writes are ignored when the FIFO is full.
7. Underflow protection: Reads are ignored when the FIFO is empty.

# Tools Used 

1. Verilog HDL
2. AMD Vivado 2026.2
3. Visual Studio Code
4. ChatGPT- Assistance in Testbench development and Debugging

**Author**

**Aman Ghoroi**















