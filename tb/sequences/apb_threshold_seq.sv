//------------------------------------------------------------------------------
// File: apb_threshold_seq.sv
// Description: APB sequence to test almost full / almost empty thresholds
//------------------------------------------------------------------------------

class apb_threshold_seq extends apb_base_seq;

  `uvm_object_utils(apb_threshold_seq)

  function new(string name = "apb_threshold_seq");
    super.new(name);
  endfunction

  virtual task body();
    apb_item tr;

    `uvm_info("TH_SEQ", "Starting threshold sequence", UVM_MEDIUM)

    // ------------------------------------------------------------
    // Enable FIFO
    // CTRL: EN = 1
    // ------------------------------------------------------------
    tr = apb_item::type_id::create("tr");
    tr.write = 1;
    tr.addr  = 32'h00;
    tr.wdata = 32'b1;
    start_item(tr);
    finish_item(tr);

    // ------------------------------------------------------------
    // Set thresholds
    // almost_full = 4
    // almost_empty = 2
    // ------------------------------------------------------------
    tr = apb_item::type_id::create("tr");
    tr.write = 1;
    tr.addr  = 32'h04;
    tr.wdata = {16'd0, 8'd2, 8'd4};
    start_item(tr);
    finish_item(tr);

    // ------------------------------------------------------------
    // Write 5 items (should trigger almost full)
    // ------------------------------------------------------------
    repeat (5) begin
      tr = apb_item::type_id::create("tr");
      tr.write = 1;
      tr.addr  = 32'h0C;
      tr.wdata = $random;
      start_item(tr);
      finish_item(tr);
    end

    // ------------------------------------------------------------
    // Read STATUS (check almost_full)
    // ------------------------------------------------------------
    tr = apb_item::type_id::create("tr");
    tr.write = 0;
    tr.addr  = 32'h08;
    start_item(tr);
    finish_item(tr);

    // ------------------------------------------------------------
    // Read all data (go below almost empty)
    // ------------------------------------------------------------
    repeat (5) begin
      tr = apb_item::type_id::create("tr");
      tr.write = 0;
      tr.addr  = 32'h0C;
      start_item(tr);
      finish_item(tr);
    end

    // ------------------------------------------------------------
    // Read STATUS again (check almost_empty)
    // ------------------------------------------------------------
    tr = apb_item::type_id::create("tr");
    tr.write = 0;
    tr.addr  = 32'h08;
    start_item(tr);
    finish_item(tr);

    `uvm_info("TH_SEQ", "Threshold sequence completed", UVM_MEDIUM)
  endtask

endclass
