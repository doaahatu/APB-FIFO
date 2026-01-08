//------------------------------------------------------------------------------
// File: apb_driver.sv
// Description: APB driver - drives APB protocol to DUT
//------------------------------------------------------------------------------

class apb_driver extends uvm_driver #(apb_item);

  `uvm_component_utils(apb_driver)

  // Virtual interface (driver modport)
  virtual apb_if.DRV vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  //--------------------------------------------------------------------------
  // Build phase: get virtual interface
  //--------------------------------------------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if.DRV)::get(this, "", "vif", vif)) begin
      `uvm_fatal("APB_DRV", "Virtual interface not found for apb_driver")
    end
  endfunction

  //--------------------------------------------------------------------------
  // Run phase
  //--------------------------------------------------------------------------
  task run_phase(uvm_phase phase);
    apb_item tr;

    // Drive bus idle initially
    vif.drive_idle();

    forever begin
      seq_item_port.get_next_item(tr);
      drive_transfer(tr);
      seq_item_port.item_done();
    end
  endtask

  //--------------------------------------------------------------------------
  // Drive a single APB transfer
  //--------------------------------------------------------------------------
  task drive_transfer(apb_item tr);

    // ---------------- SETUP phase ----------------
    @(posedge vif.PCLK);
    vif.cb_drv.PSEL    <= 1'b1;
    vif.cb_drv.PENABLE <= 1'b0;
    vif.cb_drv.PWRITE  <= tr.write;
    vif.cb_drv.PADDR   <= tr.addr;
    vif.cb_drv.PWDATA  <= tr.wdata;

    // ---------------- ENABLE phase ----------------
    @(posedge vif.PCLK);
    vif.cb_drv.PENABLE <= 1'b1;

    // Wait for PREADY
    do @(posedge vif.PCLK); while (!vif.cb_drv.PREADY);

    // Capture read data / error
    if (!tr.write) begin
      tr.rdata = vif.cb_drv.PRDATA;
    end
    tr.slverr = vif.cb_drv.PSLVERR;

    // ---------------- IDLE ----------------
    @(posedge vif.PCLK);
    vif.drive_idle();

  endtask

endclass
