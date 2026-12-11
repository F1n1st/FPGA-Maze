# Generic Verilog Runner for FPGA-Maze (OSS CAD Suite)
# Uses OSS_BIN if that folder exists; otherwise uses tools from your system PATH.
OSS_BIN ?= $(HOME)/.gemini/antigravity/scratch/oss-cad-suite/bin
ifneq ($(wildcard $(OSS_BIN)),)
export PATH := $(OSS_BIN):$(PATH)
endif

# Usage examples:
#   make sim   SRC=milestone1_basics/counter.v TB=milestone1_basics/tb_counter.v
#   make wave  VCD=wave.vcd
#   make check SRC=milestone1_basics/counter.v TOP=counter
#   make flash BIT=top.bit

SRC ?=
TB  ?=
TOP ?= top
VCD ?= wave.vcd
BIT ?= top.bit

.PHONY: help sim wave check flash clean

help:
	@echo "Commands:"
	@echo "  make sim   SRC=path/to/mod.v TB=path/to/tb.v   # Compile & simulate with iverilog"
	@echo "  make wave  VCD=wave.vcd                        # Open waveform in GTKWave"
	@echo "  make check SRC=path/to/mod.v TOP=mod_name      # Offline Lattice ECP5 synthesis check"
	@echo "  make flash BIT=path/to/top.bit                 # Flash bitstream to ULX3S (US1 port)"
	@echo "  make clean                                     # Remove sim.out and .vcd files"

sim:
	@if [ -z "$(SRC)" ] && [ -z "$(TB)" ]; then \
		echo "Specify files, e.g.: make sim SRC=milestone1_basics/counter.v TB=milestone1_basics/tb_counter.v"; \
		exit 1; \
	fi
	iverilog -o sim.out $(SRC) $(TB)
	vvp sim.out

wave:
	gtkwave $(VCD) &

check:
	@if [ -z "$(SRC)" ]; then \
		echo "Specify source file, e.g.: make check SRC=milestone1_basics/counter.v TOP=counter"; \
		exit 1; \
	fi
	yosys -q -p "read_verilog $(SRC); synth_ecp5 -top $(TOP); stat"

flash:
	openFPGALoader -b ulx3s $(BIT)

clean:
	rm -f sim.out *.vcd
