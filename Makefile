
# ============================================================
# Verilator 5 - SystemVerilog Simulation Makefile
# ============================================================

# Project configuration
TOP_MODULE  ?= tb
MAKE        ?= make
VERILATOR   ?= verilator
WAIVERS     ?= 

# Directories
BUILDIR     := build
OBJ_DIR     := ./obj_dir
TB_DIR      := tb
# Source list
SOURCE_LIST := $(TB_DIR)/tb.f

# Simulation executable
SIM_EXE     := $(OBJ_DIR)/sim

# Verilator flags
EFLAGS      ?= 

VFLAGS      := -clean -linedebug -gateloopwarn --timing \
               --timescale 1ns/1ps \
               --assert \
               --trace-fst \
               -Wall \
               $(EFLAGS)

# Compilation flags
VBUILD      := --binary \
               -j 0 \
               --Mdir $(OBJ_DIR) \
               -o sim

XRUN := xrun
XFLAGS := -gui -timescale 1ns/1ps -access +rwc

# Simulation arguments
SIM_ARGS   ?=

DEFINES    ?= 
# ============================================================
# Default target
# ============================================================

.DEFAULT_GOAL := all

.PHONY: all sw $(BUILDIR) lint compile sim wave clean distclean help

all: $(BUILDIR) sw lint compile sim

# ============================================================
# Build directory
# ============================================================

$(BUILDIR):
	mkdir -p build/

# ============================================================
# Compile sw
# ============================================================

sw:
	$(MAKE) -C sw PROJECT=$(PROJECT)

# ============================================================
# Lint
# ============================================================

lint: $(BUILDIR)
	@echo "[LINT] Checking SystemVerilog..."

	cd $(BUILDIR)/ && $(VERILATOR) \
		--lint-only \
		$(VFLAGS) \
		--top-module $(TOP_MODULE) \
        $(WAIVERS) \
		-f ../$(SOURCE_LIST) \
        $(DEFINES)

# ============================================================
# Compile
# ============================================================

verilator-compile: verilator-lint
	@echo "[BUILD] Compiling project..."

	cd $(BUILDIR)/ && $(VERILATOR) \
		$(VFLAGS) \
		$(VBUILD) \
		--top-module $(TOP_MODULE) \
        $(WAIVERS) \
		-f ../$(SOURCE_LIST) \
        $(DEFINES)

	@echo "[BUILD] Compilation successful"

# ============================================================
# Verilator-Simulation
# ============================================================

verilator-sim: sw verilator-compile
	@echo "[SIM] Starting simulation..."

	cd $(BUILDIR)/ && $(SIM_EXE) $(SIM_ARGS) \
		2>&1 | tee ./sim.log

	@echo "[SIM] Simulation finished"

# ============================================================
# Xcelium-Simulation
# ============================================================
xcelium-sim: $(BUILDIR)
	@echo "[SIM] Starting simulation..."
	cd $(BUILDIR)/ && $(XRUN) -q -f ../$(SOURCE_LIST) $(XFLAGS) $(SIM_ARGS) -top $(TOP_MODULE) $(DEFINES)
 
# ============================================================
# Cleanup
# ============================================================

clean:
	@echo "[CLEAN] Removing simulation outputs..."
	rm -rf $(OBJ_DIR)
	rm -f $(BUILDIR)/sim.log
	rm -f $(BUILDIR)/waveform.fst

distclean:
	rm -rf $(BUILDIR)

# ============================================================
# Help
# ============================================================

help:
	@echo ""
	@echo "Verilator 5 Makefile"
	@echo "--------------------"
	@echo "make check      - Check dependencies"
	@echo "make lint       - Run RTL lint"
	@echo "make compile    - Compile simulation"
	@echo "make sim        - Compile and simulate"
	@echo "make all        - Run complete flow"
	@echo "make wave       - Open GTKWave"
	@echo "make clean      - Remove generated files"
	@echo "make distclean  - Remove entire build directory"
	@echo ""

