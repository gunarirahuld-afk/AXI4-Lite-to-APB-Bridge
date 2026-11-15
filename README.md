# AXI4-Lite to APB Bridge (SystemVerilog)

A 32-bit bridge that converts AXI4-Lite read and write transactions into APB setup/access transfers and returns the APB response (including `PSLVERR` as `SLVERR`) on the AXI side.

## Features

- Parameterised address and data width (default 32-bit)
- Independent AW and W channel capture, then a single APB write
- APB setup and access phases with `PREADY` wait states
- `PSTRB` passed through from `WSTRB`
- `PSLVERR` mapped to AXI `BRESP`/`RRESP` = `2'b10`
- Writes take priority when a read and a write arrive together

## FSM

`IDLE → WRITE_SETUP → WRITE_ACCESS → WRITE_RESP → IDLE`
`IDLE → READ_SETUP → READ_ACCESS → READ_RESP → IDLE`

## Files

| File | Description |
|---|---|
| `axi_apb_bridge.sv` | Bridge RTL |
| `tb_axi_apb.sv` | Testbench with a simple APB slave model |
| `axi_apb.vcd` | Simulation waveform |
| `axi_apb_schematic.dot`, `axi_apb_schematic.png` | Yosys RTL schematic |

## Run it

```bash
iverilog -g2012 -o axi_apb_sim axi_apb_bridge.sv tb_axi_apb.sv
vvp axi_apb_sim
gtkwave axi_apb.vcd
```

Expected output:

```text
AXI WRITE COMPLETE
Write Address = 00001000
Write Data    = deadbeef
Write Response = 00

AXI READ COMPLETE
Read Address  = 00001000
Read Data     = 12345678
Read Response = 00

READ TEST: PASS
```

## Synthesis

```text
read_verilog -sv axi_apb_bridge.sv
prep -top axi_apb_bridge
check            # Found and reported 0 problems
show -format dot -prefix axi_apb_schematic
```

![RTL schematic](axi_apb_schematic.png)

## Tools

SystemVerilog, Icarus Verilog, GTKWave, Yosys, Graphviz

## Author

**Rahul Dayanand Gunari**, B.E. Electronics & Communication, Sri Venkateshwara College of Engineering, Bengaluru
[GitHub](https://github.com/gunarirahuld-afk) · gunarirahuld@gmail.com
