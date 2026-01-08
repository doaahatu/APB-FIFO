//------------------------------------------------------------------------------
// File: threshold_test.sv
// Description: Test for FIFO threshold flags
//------------------------------------------------------------------------------

class threshold_test extends base_test;

  `uvm_component_utils(threshold_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    apb_threshold_seq seq;

    phase.raise_objection(this);

    `uvm_info("TH_TEST", "Starting threshold test", UVM_MEDIUM)

    seq = apb_threshold_seq::type_id::create("seq");
    seq.start(env.apb_ag.seqr);

    phase.drop_objection(this);
  endtask

endclass
