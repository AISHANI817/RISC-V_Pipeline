# RISC-V_Pipeline
RTL design and verification of RV32I single-cycle and 5-stage pipelined RISC-V processors using Verilog/SystemVerilog, with testbenches, waveform analysis, forwarding, hazard handling, and instruction-level verification.

# RISC-V Processor Design and Verification

## Project Overview

This project presents the RTL design and verification of a 32-bit RISC-V processor based on the RV32I instruction set architecture.

The project contains two processor implementations:

1. A single-cycle RISC-V processor
2. A 5-stage pipelined RISC-V processor

The processors were designed using Verilog, while SystemVerilog testbenches, assertions, and waveform analysis were used for functional verification.

The main purpose of this project is to understand processor datapath design, instruction execution, pipelining, control-signal generation, data forwarding, hazard detection, and RTL verification.

## Processor Implementations

### Single-Cycle Processor

In the single-cycle processor, each instruction completes all required operations within one clock cycle.

The processor performs:

* Instruction fetch
* Instruction decode
* Register-file read
* Immediate generation
* ALU operation
* Data-memory access
* Register write-back

Although several combinational blocks are involved, the architectural state is updated only at the active clock edge.

### 5-Stage Pipelined Processor

The pipelined processor divides instruction execution into five stages:

1. Instruction Fetch — IF
2. Instruction Decode — ID
3. Execute — EX
4. Memory Access — MEM
5. Write Back — WB

Pipeline registers transfer data and control signals between these stages.

The pipelined design allows multiple instructions to be processed simultaneously in different stages, improving instruction throughput.

## Pipeline Stages

### Instruction Fetch

The fetch stage:

* Reads the current program counter
* Fetches the instruction from instruction memory
* Calculates `PC + 4`
* Selects the next program-counter value
* Transfers the instruction and program counter into the IF/ID pipeline register

### Instruction Decode

The decode stage:

* Decodes the opcode and function fields
* Reads source registers from the register file
* Generates the immediate value
* Generates processor control signals
* Transfers operands and control signals into the ID/EX pipeline register

### Execute

The execute stage:

* Selects ALU operands
* Performs arithmetic and logical operations
* Calculates branch target addresses
* Evaluates branch conditions
* Applies forwarded data when dependencies are detected
* Transfers results into the EX/MEM pipeline register

### Memory Access

The memory stage:

* Writes data to memory for store instructions
* Reads data from memory for load instructions
* Transfers memory data, ALU results, destination-register addresses, and control signals into the MEM/WB pipeline register

### Write Back

The write-back stage selects the final result and writes it into the destination register.

The result may come from:

* The ALU
* Data memory
* `PC + 4`

## Major RTL Modules

The project includes modules such as:

* Program counter
* Instruction memory
* Register file
* Immediate generator
* Main control unit
* ALU decoder
* Arithmetic logic unit
* Data memory
* Multiplexers
* Pipeline registers
* Forwarding unit
* Hazard-detection unit
* Single-cycle top module
* Pipelined processor top module

## Supported Instruction Categories

The processor is designed to support basic RV32I instruction categories, including:

* R-type arithmetic and logical instructions
* I-type arithmetic and load instructions
* S-type store instructions
* B-type conditional branch instructions
* J-type jump instructions, where implemented

Example instructions include:

* `ADD`
* `SUB`
* `AND`
* `OR`
* `SLT`
* `ADDI`
* `LW`
* `SW`
* `BEQ`
* `JAL`

Support for individual instructions depends on the current control-unit implementation.

## Example Test Program

A sample test program initializes registers and performs arithmetic and memory operations.

Example expected register values:

```text
x5  = 5
x6  = 3
x7  = 8
x8  = 10
x9  = 1
x10 = 11
```

The program is converted into machine-code instructions and loaded into instruction memory using a hexadecimal file.

```verilog
$readmemh("memfile.hex", mem);
```

## Verification Methodology

The processor is verified using SystemVerilog testbenches and waveform analysis.

The verification process includes:

* Clock and reset generation
* Instruction-memory initialization
* Monitoring the program counter
* Checking fetched instructions
* Observing register-file operands
* Checking generated immediate values
* Verifying ALU operations
* Monitoring memory read and write operations
* Checking destination-register addresses
* Verifying final write-back results
* Comparing actual register values with expected values

Important pipeline signals such as `PCF`, `InstrF`, `InstrD`, `PCE`, `ALU_ResultM`, `RD_W`, `RegWriteW`, and `ResultW` are monitored during simulation.

## Assertions

SystemVerilog Assertions can be used to verify important processor properties, such as:

* The program counter increments by four during sequential execution
* Register `x0` always remains zero
* A register is updated only when register-write control is enabled
* Data memory is written only when memory-write control is enabled
* Pipeline registers are reset correctly
* Valid control signals propagate through the pipeline
* Forwarding is applied when source and destination registers match

## Tools Used

* Verilog HDL
* SystemVerilog
* QuestaSim / ModelSim
* RARS RISC-V Assembler and Runtime Simulator
* Git and GitHub
* Waveform-based debugging

## Running the Simulation

Compile the RTL and testbench files using QuestaSim or ModelSim.

Example commands:

```tcl
vlib work
vlog rtl/*.v
vlog tb/*.sv
vsim work.pipeline_tb
add wave -r sim:/pipeline_tb/*
run -all
```

The exact file paths and testbench names may need to be updated according to the local directory structure.

## Key Learning Outcomes

This project provided practical experience in:

* RISC-V instruction formats
* Processor datapath design
* Control-unit design
* Verilog RTL coding
* Single-cycle processor architecture
* Pipeline-register implementation
* Five-stage pipelining
* Data and control hazards
* Forwarding and hazard detection
* SystemVerilog testbench development
* Assertion-based verification
* Waveform debugging
* Git-based project management

## Future Improvements

Future enhancements may include:

* Complete RV32I instruction support
* Improved branch handling
* Pipeline flushing
* Load-use hazard stalling
* Additional forwarding paths
* Separate instruction and data caches
* Branch prediction
* CSR instruction support
* Interrupt and exception handling
* UVM-based verification environment
* Functional coverage
* FPGA implementation
* Synthesis and timing analysis

## Author

Aishani Sinha

RISC-V RTL Design and Verification Project
