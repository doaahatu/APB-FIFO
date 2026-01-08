//------------------------------------------------------------------------------
// File: clr_test.sv
// Description: Test for FIFO clear (CLR) behavior
//------------------------------------------------------------------------------

class clr_test extends base_test;

  `uvm_component_utils(clr_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    apb_clr_seq seq;

    phase.raise_objection(this);

    `uvm_info("CLR_TEST", "Starting CLR test", UVM_MEDIUM)

    seq = apb_clr_seq::type_id::create("seq");
    seq.start(env.apb_ag.seqr);

    phase.drop_objection(this);
  endtask

endclass