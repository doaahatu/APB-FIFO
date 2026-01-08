//------------------------------------------------------------------------------
// File: underflow_test.sv
// Description: Test for FIFO underflow behavior
//------------------------------------------------------------------------------

class underflow_test extends base_test;

  `uvm_component_utils(underflow_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    apb_underflow_seq seq;

    phase.raise_objection(this);

    `uvm_info("UDF_TEST", "Starting underflow test", UVM_MEDIUM)

    seq = apb_underflow_seq::type_id::create("seq");
    seq.start(env.apb_ag.seqr);

    phase.drop_objection(this);
  endtask

endclass