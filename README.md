# APB-Based GPIO Controller

A Verilog HDL implementation of a 32-bit General-Purpose Input/Output (GPIO) peripheral connected through an AMBA APB-style slave interface. The design was developed as an internship project and verified through module-level and top-level simulation in ModelSim.

## Project scope

The RTL integrates five modules:

- **`apb_interface`** – APB control/state logic, address and write-data forwarding, read-data selection, ready indication, and interrupt forwarding.
- **`gpio_registers`** – memory-mapped GPIO data, direction, auxiliary selection, external-clock configuration, and interrupt registers.
- **`aux_interface`** – registers the 32-bit auxiliary input.
- **`io_interface`** – implements 32 bidirectional GPIO pads using tri-state buffers.
- **`top_module`** – connects the functional blocks into the complete peripheral.

The APB state machine uses `IDLE`, `SETUP`, and `ENABLE` states. The design exposes 32-bit APB address/data paths and 32 bidirectional GPIO pads.

## Register map

The address constants below are defined in `rtl/gpio_registers.v`.

| Register | Offset | Function in RTL |
|---|---:|---|
| `RGPIO_IN` | `0x00` | Sampled GPIO input data |
| `RGPIO_OUT` | `0x04` | GPIO output data |
| `RGPIO_OE` | `0x08` | GPIO output-enable control |
| `RGPIO_INTE` | `0x0C` | Interrupt enable |
| `RGPIO_PTRIG` | `0x10` | Interrupt polarity/trigger selection |
| `RGPIO_AUX` | `0x14` | Auxiliary source selection |
| `RGPIO_CTRL` | `0x18` | Interrupt controller enable/status control |
| `RGPIO_INTS` | `0x1C` | Interrupt status |
| `RGPIO_ECLK` | `0x20` | External-clock input sampling selection |
| `RGPIO_NEC` | `0x24` | External-clock edge selection |

All register offsets are byte offsets. Refer to the RTL for exact bit-level behavior.

## Repository layout

```text
apb-based-gpio/
├── rtl/
│   ├── apb_interface.v
│   ├── gpio_registers.v
│   ├── aux_interface.v
│   ├── io_interface.v
│   └── top_module.v
├── testbench/
│   ├── tb_apb.v
│   ├── tb_register.v
│   ├── tb_aux.v
│   ├── tb_io.v
│   └── tb_top.v
└── docs/
    ├── APB_GPIO_Project_Report.pdf
    └── APB_GPIO_Presentation.pptx
```

## Simulation

The supplied testbenches are Verilog testbenches intended for ModelSim. From the repository root, compile the RTL and testbenches:

```tcl
vlib work
vlog rtl/apb_interface.v
vlog rtl/gpio_registers.v
vlog rtl/aux_interface.v
vlog rtl/io_interface.v
vlog rtl/top_module.v
vlog testbench/tb_apb.v
vlog testbench/tb_register.v
vlog testbench/tb_aux.v
vlog testbench/tb_io.v
vlog testbench/tb_top.v
```

Run an individual testbench:

```tcl
vsim work.tb_top
add wave *
run -all
```

Other available top-level testbench modules are `tb_apb`, `tb_register`, `tb_aux`, and `tb_io`. Select one at a time with `vsim work.<testbench_module>`.

## Verification included

The project files include separate testbenches for the APB interface, GPIO registers, auxiliary interface, bidirectional I/O interface, and integrated top module. The archived ModelSim transcript in the original working folder recorded successful compilation of the principal RTL and testbench files and simulation runs for these testbench modules.

The testbenches exercise examples including APB register reads/writes, GPIO output-enable behavior, bidirectional pad driving, auxiliary input sampling, and top-level integration.

**Verification note:** This repository documents the supplied RTL and simulation environment. The transcript is historical evidence from the original project folder; the simulations have not been independently rerun as part of preparing this repository. No claim is made here about UVM, formal verification, code coverage, physical synthesis, FPGA programming, timing closure, or ASIC fabrication.

## Tools

- Verilog HDL
- ModelSim (original project transcript identifies ModelSim Intel FPGA Edition 2020.1)

## Further work

Potential extensions include stronger self-checking testbenches, protocol assertions, automated regression scripts, coverage collection, and synthesis/timing evaluation.

## Project documentation

The `docs/` directory contains the project report and presentation supplied with the original project files.
