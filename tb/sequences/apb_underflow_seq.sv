//------------------------------------------------------------------------------
// File: apb_underflow_seq.sv
// Description: Sequence to test FIFO underflow behavior
//------------------------------------------------------------------------------

class apb_underflow_seq extends apb_base_seq;

  `uvm_object_utils(apb_underflow_seq)

  localparam bit [7:0] CTRL_O   = 8'h00;
  localparam bit [7:0] STATUS_O = 8'h08;
  localparam bit [7:0] DATA_O   = 8'h0C;

  function new(string name="apb_underflow_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] r;

    `uvm_info("UDF_SEQ", "Starting underflow sequence", UVM_MEDIUM)

    // ----------------------------------------------------
    // 1) Enable FIFO
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b001); // EN=1

    // ----------------------------------------------------
    // 2) Read DATA while FIFO is empty → underflow expected
    // ----------------------------------------------------
    apb_read(DATA_O, r);
    `uvm_info("UDF_SEQ",
      $sformatf("Read DATA on empty FIFO: 0x%08h", r),
      UVM_MEDIUM)

    // ----------------------------------------------------
    // 3) Read STATUS (underflow flag should be set)
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("UDF_SEQ",
      $sformatf("STATUS after underflow: 0x%08h", r),
      UVM_MEDIUM)

    // ----------------------------------------------------
    // 4) Read DATA again (underflow should stay sticky)
    // ----------------------------------------------------
    apb_read(DATA_O, r);

    // ----------------------------------------------------
    // 5) Read STATUS again to confirm sticky behavior
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("UDF_SEQ",
      $sformatf("STATUS after repeated underflow: 0x%08h", r),
      UVM_MEDIUM)

    // ----------------------------------------------------
    // 6) Clear FIFO (CLR should clear underflow flag)
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b010); // CLR=1
    apb_write(CTRL_O, 32'b001); // EN=1 again

    // ----------------------------------------------------
    // 7) Read STATUS after clear
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("UDF_SEQ",
      $sformatf("STATUS after CLR: 0x%08h", r),
      UVM_MEDIUM)

    `uvm_info("UDF_SEQ", "Underflow sequence completed", UVM_MEDIUM)

  endtask

endclass
