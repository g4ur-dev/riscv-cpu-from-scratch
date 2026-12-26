## ALU
32-bit RV32I ALU with 10 operations and a zero flag.
Passes 22 directed tests in Icarus Verilog.

![ALU block diagram](docs/alu_rtl.svg)

Generic Yosys cell counts: [alu_stats.txt](docs/alu_stats.txt)

## Register file
32 x 32-bit registers, two combinational read ports, one clocked write port, x0 hardwired to zero.
Passes directed testbench in Icarus Verilog.

![Register file block diagram](docs/regfile_rtl.svg)

Generic Yosys cell counts: [regfile_stats.txt](docs/regfile_stats.txt)