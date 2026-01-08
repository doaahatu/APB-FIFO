//------------------------------------------------------------------------------
// File: apb_clr_seq.sv
// Description: Sequence to test FIFO clear (CLR) behavior
//------------------------------------------------------------------------------

class apb_clr_seq extends apb_base_seq;

  `uvm_object_utils(apb_clr_seq)

  localparam bit [7:0] CTRL_O   = 8'h00;
  localparam bit [7:0] STATUS_O = 8'h08;
  localparam bit [7:0] DATA_O   = 8'h0C;

  function new(string name="apb_clr_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] r;

    `uvm_info("CLR_SEQ", "Starting CLR sequence", UVM_MEDIUM)

    // ----------------------------------------------------
    // 1) Enable FIFO
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b001); // EN=1

    // ----------------------------------------------------
    // 2) Push some data
    // ----------------------------------------------------
    repeat (5) begin
      apb_write(DATA_O, $urandom_range(0,255));
    end

    // ----------------------------------------------------
    // 3) Force overflow and underflow flags
    // ----------------------------------------------------
    // Overflow: fill FIFO and push extra
    repeat (11) begin
      apb_write(DATA_O, $urandom_range(0,255));
    end
    apb_write(DATA_O, 32'hAA); // overflow

    // Underflow: pop more than available
    repeat (20) begin
      apb_read(DATA_O, r);
    end

    // ----------------------------------------------------
    // 4) Read STATUS before CLR
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("CLR_SEQ",
      $sformatf("STATUS before CLR: 0x%08h", r),
      UVM_MEDIUM)

    // ----------------------------------------------------
    // 5) Apply CLR
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b010); // CLR=1

    // ----------------------------------------------------
    // 6) Re-enable FIFO (CLR is self-clearing)
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b001); // EN=1

    // ----------------------------------------------------
    // 7) Read STATUS after CLR
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("CLR_SEQ",
      $sformatf("STATUS after CLR: 0x%08h", r),
      UVM_MEDIUM)

    // ----------------------------------------------------
    // 8) Try a clean push/pop after CLR
    // ----------------------------------------------------
    apb_write(DATA_O, 32'h55);
    apb_read(DATA_O, r);

    `uvm_info("CLR_SEQ", "CLR sequence completed", UVM_MEDIUM)

  endtask

endclass
