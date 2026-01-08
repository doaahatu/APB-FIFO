//------------------------------------------------------------------------------
// File: apb_pkg.sv
// Description: APB package - includes all APB components
//------------------------------------------------------------------------------

package apb_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

   import fifo_rm_pkg::*;

  //import fifo_rm_pkg::*;
 

  // ---------------- Reference Model ----------------
 // `include "../../dut_rm/fifo_ref_model.sv"

  // ---------------- APB Agent ----------------
  `include "../agent/sequencer/apb_item.sv"
  `include "../agent/sequencer/apb_sequencer.sv"
  `include "../agent/driver/apb_driver.sv"
  `include "../agent/monitor/apb_monitor.sv"
  `include "../agent/apb_agent.sv"

  // ---------------- Sequences ----------------
  `include "../sequences/apb_base_seq.sv"
  `include "../sequences/apb_overflow_seq.sv"
  `include "../sequences/apb_underflow_seq.sv"
  `include "../sequences/apb_clr_seq.sv"
  `include "../sequences/apb_threshold_seq.sv"
  `include "../sequences/apb_stress_seq.sv"
     

  // ---------------- Scoreboard ----------------
  `include "../env/scoreboard/fifo_scoreboard.sv"

  // ---------------- Environment ----------------
  `include "../env/fifo_env.sv"

  //  ---------------- tests  ----------------
  `include "../tests/base_test.sv"
  `include "../tests/overflow_test.sv"
  `include "../tests/underflow_test.sv"
  `include "../tests/clr_test.sv"
  `include "../tests/threshold_test.sv"
  `include "../tests/stress_test.sv"


endpackage

