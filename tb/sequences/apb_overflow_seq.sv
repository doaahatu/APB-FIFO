//------------------------------------------------------------------------------
// File: apb_overflow_seq.sv
// Description: Sequence to test FIFO overflow behavior
//------------------------------------------------------------------------------

class apb_overflow_seq extends apb_base_seq;

  `uvm_object_utils(apb_overflow_seq)

  localparam bit [7:0] CTRL_O   = 8'h00;
  localparam bit [7:0] STATUS_O = 8'h08;
  localparam bit [7:0] DATA_O   = 8'h0C;

  function new(string name="apb_overflow_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] r;

    `uvm_info("OVF_SEQ", "Starting overflow sequence", UVM_MEDIUM)

    // ----------------------------------------------------
    // 1) Enable FIFO, DROP_ON_FULL = 0
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b001); // EN=1, CLR=0, DROP_ON_FULL=0

    // ----------------------------------------------------
    // 2) Fill FIFO completely (DEPTH = 16)
    // ----------------------------------------------------
    repeat (16) begin
      apb_write(DATA_O, $urandom_range(0,255));
    end

    // ----------------------------------------------------
    // 3) One extra push → overflow expected
    // ----------------------------------------------------
    apb_write(DATA_O, 32'hAA);

    // ----------------------------------------------------
    // 4) Read STATUS (scoreboard will check overflow flag)
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("OVF_SEQ",
      $sformatf("STATUS after overflow (DROP=0): 0x%08h", r),
      UVM_MEDIUM)

    // ----------------------------------------------------
    // 5) Clear FIFO
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b010); // CLR=1
    apb_write(CTRL_O, 32'b001); // EN=1 again

    // ----------------------------------------------------
    // 6) Enable DROP_ON_FULL = 1
    // ----------------------------------------------------
    apb_write(CTRL_O, 32'b101); // EN=1, DROP_ON_FULL=1

    // ----------------------------------------------------
    // 7) Fill FIFO again
    // ----------------------------------------------------
    repeat (16) begin
      apb_write(DATA_O, $urandom_range(0,255));
    end

    // ----------------------------------------------------
    // 8) Extra push → drop silently, overflow flag expected
    // ----------------------------------------------------
    apb_write(DATA_O, 32'hBB);

    // ----------------------------------------------------
    // 9) Read STATUS again
    // ----------------------------------------------------
    apb_read(STATUS_O, r);
    `uvm_info("OVF_SEQ",
      $sformatf("STATUS after overflow (DROP=1): 0x%08h", r),
      UVM_MEDIUM)

    `uvm_info("OVF_SEQ", "Overflow sequence completed", UVM_MEDIUM)

  endtask

endclass
