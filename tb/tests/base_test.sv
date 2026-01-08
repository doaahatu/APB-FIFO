//------------------------------------------------------------------------------
// File: base_test.sv
// Description: Base UVM test
//------------------------------------------------------------------------------

`include "uvm_macros.svh"
import uvm_pkg::*;

class base_test extends uvm_test;
  `uvm_component_utils(base_test)

  // environment handle
  fifo_env env;

  function new(string name="base_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = fifo_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    // base test: no sequence, just sanity
    #100;
    phase.drop_objection(this);
  endtask

endclass

