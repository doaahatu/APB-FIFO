//------------------------------------------------------------------------------
// File: overflow_test.sv
// Description: Test for FIFO overflow behavior
//------------------------------------------------------------------------------

class overflow_test extends base_test;

  `uvm_component_utils(overflow_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    apb_overflow_seq seq;

    phase.raise_objection(this);

    `uvm_info("OVF_TEST", "Starting overflow test", UVM_MEDIUM)

    seq = apb_overflow_seq::type_id::create("seq");
    seq.start(env.apb_ag.seqr);

    phase.drop_objection(this);
  endtask

endclass
