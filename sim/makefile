# ============================================
# UVM APB FIFO Testbench Makefile
# Simulator: Synopsys VCS
# ============================================

BASE := ..

# ---------- Directories ----------
RTL_DIR   := $(BASE)/rtl
TB_DIR    := $(BASE)/tb
ENV_DIR   := $(TB_DIR)/env
AGT_DIR   := $(ENV_DIR)/agent
IF_DIR    := $(TB_DIR)/interface
PKG_DIR   := $(TB_DIR)/packages
SEQ_DIR   := $(TB_DIR)/sequences
TEST_DIR  := $(TB_DIR)/tests
RM_DIR    := $(BASE)/dut_rm

# ---------- RTL ----------
DUT_FILE := $(RTL_DIR)/design.sv

# ---------- TB / UVM ----------
INTERFACE_FILE := $(IF_DIR)/apb_if.sv
RM_FILE        := $(RM_DIR)/fifo_ref_model.sv
PACKAGE_FILE   := $(PKG_DIR)/apb_pkg.sv
TOP_TB         := $(TB_DIR)/top_tb.sv

# ---------- File list (compile order) ----------
ALL_FILES := \
  $(DUT_FILE) \
  $(INTERFACE_FILE) \
  $(RM_FILE) \
  $(PACKAGE_FILE) \
  $(TOP_TB)

# ---------- Default test ----------
TEST_NAME ?= base_test
SEED      ?= 1

# ---------- VCS ----------
VCS  := vcs
SIMV := ./simv

# ---------- VCS compile flags ----------
VCS_FLAGS := -full64 -sverilog -ntb_opts uvm \
             -debug_access+all \
             +define+UVM_NO_DPI

# ---------- Include directories ----------
INCDIR := \
  +incdir+$(RTL_DIR) \
  +incdir+$(RM_DIR) \
  +incdir+$(TB_DIR) \
  +incdir+$(ENV_DIR) \
  +incdir+$(AGT_DIR) \
  +incdir+$(IF_DIR) \
  +incdir+$(PKG_DIR) \
  +incdir+$(SEQ_DIR) \
  +incdir+$(TEST_DIR)

# ---------- UVM runtime options ----------
UVM_OPTS := \
  +UVM_TESTNAME=$(TEST_NAME) \
  +ntb_random_seed=$(SEED) \
  +UVM_VERBOSITY=UVM_MEDIUM

# ---------- Targets ----------
.PHONY: all compile run test gui clean list

# Default
all: compile run

# ---------- Compile ----------
compile:
	@echo "Compiling with VCS..."
	$(VCS) $(VCS_FLAGS) $(INCDIR) $(ALL_FILES) -o simv

# ---------- Run ----------
run:
	@echo "Running test: $(TEST_NAME)"
	$(SIMV) $(UVM_OPTS)

# ---------- Run specific test ----------
test:
	@echo "Running test: $(test)"
	$(SIMV) +UVM_TESTNAME=$(test) +UVM_VERBOSITY=UVM_MEDIUM

# ---------- GUI (Verdi) ----------
gui:
	@echo "Running with Verdi..."
	$(SIMV) -gui $(UVM_OPTS)

# ---------- Clean ----------
clean:
	@echo "Cleaning build..."
	rm -rf simv simv.daidir csrc ucli.key *.log *.vpd *.fsdb

# ---------- List ----------
list:
	@echo "Compile order:"
	@printf "  %s\n" $(ALL_FILES)
	@echo ""
	@echo "Include dirs:"
	@printf "  %s\n" $(INCDIR)
