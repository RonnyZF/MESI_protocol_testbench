# MESI Protocol Testbench

Autocontained SystemVerilog implementation and verification flow for a
single-cache-line MESI finite-state machine. The project uses Verilator and
does not require a proprietary simulator or an external UVM installation.

## Layout

```text
rtl/mesi_fsm.sv  Synthesizable MESI state machine
tb/mesi_tb.sv    Self-checking SystemVerilog testbench
Makefile         Verilator build, lint, simulation, and waveform targets
```

## Requirements

- GNU Make
- Verilator 5.0 or later
- On Windows, a POSIX shell environment such as MSYS2 or WSL, which provides
  the standard `mkdir` and `rm` utilities used by GNU Make.

## Usage

```sh
make lint
make test
make waves
make clean
```

`make test` builds and runs the self-checking testbench. It verifies every
implemented transition and a reset issued during execution. A passing run
prints the number of checks performed and exits successfully.

`make waves` also produces `build/waves/mesi_tb.vcd`, which can be opened with
GTKWave:

```sh
gtkwave build/waves/mesi_tb.vcd
```

## State encoding

| State | Encoding |
| --- | --- |
| Modified | `2'd0` |
| Exclusive | `2'd1` |
| Shared | `2'd2` |
| Invalid | `2'd3` |

`reset` is active high and initializes the FSM to `Invalid`.
