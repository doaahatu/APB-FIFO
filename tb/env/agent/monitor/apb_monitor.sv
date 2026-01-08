//------------------------------------------------------------------------------
// File: apb_monitor.sv
// Description: APB monitor - observes bus activity
//------------------------------------------------------------------------------

class apb_monitor extends uvm_monitor;

  `uvm_component_utils(apb_monitor)

  // Virtual interface (monitor modport)
  virtual apb_if.MON vif;

  // Analysis port to scoreboard
  uvm_analysis_port #(apb_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  //--------------------------------------------------------------------------
  // Build phase
  //--------------------------------------------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if.MON)::get(this, "", "vif", vif)) begin
      `uvm_fatal("APB_MON", "Virtual interface not found for apb_monitor")
    end
  endfunction

  //--------------------------------------------------------------------------
  // Run phase: sample APB transactions
  //--------------------------------------------------------------------------
  task run_phase(uvm_phase phase);
    apb_item tr;

    forever begin
      @(posedge vif.PCLK);

      // Valid APB transfer occurs in ENABLE phase
      if (vif.cb_mon.PSEL &&
          vif.cb_mon.PENABLE &&
          vif.cb_mon.PREADY) begin

        tr = apb_item::type_id::create("tr", this);

        tr.write  = vif.cb_mon.PWRITE;
        tr.addr   = vif.cb_mon.PADDR;
        tr.wdata  = vif.cb_mon.PWDATA;
        tr.rdata  = vif.cb_mon.PRDATA;
        tr.slverr = vif.cb_mon.PSLVERR;

        ap.write(tr);
      end
    end
  endtask

endclass
