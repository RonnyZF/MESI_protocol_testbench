VERILATOR ?= verilator

TOP        := mesi_tb
BUILD_DIR  := build
OBJ_DIR    := $(BUILD_DIR)/obj_dir
WAVE_DIR   := $(BUILD_DIR)/waves
SIM        := $(OBJ_DIR)/$(TOP)

RTL_SOURCES := rtl/mesi_fsm.sv
TB_SOURCES  := tb/mesi_tb.sv
SOURCES     := $(RTL_SOURCES) $(TB_SOURCES)

VERILATOR_COMMON := --timing --assert --Wall -Wno-fatal --top-module $(TOP)

.PHONY: all lint test waves clean help

all: test

lint:
	$(VERILATOR) --lint-only $(VERILATOR_COMMON) $(SOURCES)

test: $(SIM)
	$(SIM)

$(SIM): $(SOURCES) | $(WAVE_DIR)
	$(VERILATOR) --binary --trace --coverage $(VERILATOR_COMMON) --Mdir $(OBJ_DIR) -o $(TOP) $(SOURCES)

$(WAVE_DIR):
	mkdir -p $(WAVE_DIR)

waves: test
	@echo "Waveform: $(WAVE_DIR)/$(TOP).vcd"

clean:
	$(RM) -r $(BUILD_DIR)

help:
	@echo "Targets:"
	@echo "  make lint   - lint RTL and self-checking testbench"
	@echo "  make test   - build and run the Verilator simulation"
	@echo "  make waves  - run the simulation and report the FST waveform"
	@echo "  make clean  - remove generated build artifacts"
