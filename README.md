# AXI4-Lite to APB Bridge

## Overview

This project implements a 32-bit AXI4-Lite to APB bridge using SystemVerilog RTL. The bridge converts AXI4-Lite read and write transactions into APB transactions and returns the APB response to the AXI4-Lite interface.

## Features

- 32-bit AXI4-Lite interface
- 32-bit APB interface
- AXI4-Lite read and write transactions
- APB Setup and Access phases
- AXI write response handling
- AXI read response handling
- APB ready and error response handling
- SystemVerilog RTL design
- Functional simulation
- VCD waveform generation
- GTKWave waveform verification
- Yosys RTL synthesis
- RTL schematic generation

## Project Structure

AXI4-Lite-to-APB-Bridge/
├── rtl/
│   └── axi_apb_bridge.sv
├── tb/
│   └── tb_axi_apb.sv
├── sim/
│   ├── axi_apb.vcd
│   ├── axi_apb_synth.v
│   ├── axi_apb_schematic.dot
│   └── axi_apb_schematic.png
└── README.md

## Architecture

AXI4-Lite Master
        |
        v
+----------------------+
|  AXI4-Lite to APB    |
|       Bridge         |
+----------------------+
        |
        v
    APB Interface
        |
        v
      APB Slave

## Simulation

The design was simulated using Icarus Verilog.

### Compile

iverilog -g2012 -o sim/axi_apb_sim rtl/axi_apb_bridge.sv tb/tb_axi_apb.sv

### Run

vvp sim/axi_apb_sim

### Simulation Result

AXI WRITE COMPLETE
Write Address = 00001000
Write Data    = deadbeef
Write Response = 00

AXI READ COMPLETE
Read Address  = 00001000
Read Data     = 12345678
Read Response = 00

READ TEST: PASS

======================================
AXI4-Lite to APB Bridge Test Complete
======================================

## Waveform Verification

The generated VCD waveform was verified using GTKWave.

gtkwave sim/axi_apb.vcd

The waveform verifies AXI4-Lite transactions and the corresponding APB setup and access phases.

## Yosys Synthesis

The RTL was checked and synthesized using Yosys.

read_verilog -sv rtl/axi_apb_bridge.sv
prep -top axi_apb_bridge
write_verilog -noattr sim/axi_apb_synth.v

Yosys completed the design check with:

Found and reported 0 problems

## RTL Schematic

The RTL schematic was generated using Yosys and Graphviz.

Generated file:

sim/axi_apb_schematic.png

## Tools Used

- SystemVerilog
- Icarus Verilog
- GTKWave
- Yosys
- Graphviz

## Project Status

Completed

- RTL Design
- Testbench
- Functional Simulation
- Waveform Verification
- Yosys Synthesis
- Synthesized Netlist
- RTL Schematic                                                                                                           
