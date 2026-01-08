class stress_test extends base_test;
  `uvm_component_utils(stress_test)

  function new(string name = "stress_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    apb_stress_seq seq;

    phase.raise_objection(this);
    `uvm_info("STRESS_TEST", "Starting stress test", UVM_LOW)

    seq = apb_stress_seq::type_id::create("seq");
    seq.start(env.apb_ag.seqr);

    `uvm_info("STRESS_TEST", "Stress test finished", UVM_LOW)
    phase.drop_objection(this);
  endtask

endclass
