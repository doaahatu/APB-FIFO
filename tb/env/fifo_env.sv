//------------------------------------------------------------------------------
// File: fifo_env.sv
// Description: FIFO verification environment
//------------------------------------------------------------------------------

class fifo_env extends uvm_env;

  `uvm_component_utils(fifo_env)

  apb_agent       apb_ag;
  fifo_scoreboard sb;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  //--------------------------------------------------------------------------
  // Build phase
  //--------------------------------------------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Ensure agent is ACTIVE before it's built
    uvm_config_db#(uvm_active_passive_enum)::set(this, "apb_ag", "is_active", UVM_ACTIVE);

    apb_ag = apb_agent::type_id::create("apb_ag", this);
    sb     = fifo_scoreboard::type_id::create("sb", this);
  endfunction

  //--------------------------------------------------------------------------
  // Connect phase
  //--------------------------------------------------------------------------
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (apb_ag.mon == null)
      `uvm_fatal("ENV", "Monitor is null - cannot connect to scoreboard")

    // Connect APB monitor to scoreboard
    apb_ag.mon.ap.connect(sb.ap);
  endfunction

endclass
