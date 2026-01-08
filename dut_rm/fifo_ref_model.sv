//------------------------------------------------------------------------------
// File: fifo_ref_model.sv
// Description: Golden reference model for APB FIFO
//------------------------------------------------------------------------------

package fifo_rm_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class fifo_ref_model extends uvm_object;
    `uvm_object_utils(fifo_ref_model)

    // -------------------------------------------------
    // FIFO storage
    // -------------------------------------------------
    byte fifo_q[$];
    localparam int DEPTH = 16;

    // -------------------------------------------------
    // Control / configuration
    // -------------------------------------------------
    bit en;
    bit drop_on_full;
    bit [7:0] almost_full_th;
    bit [7:0] almost_empty_th;

    // -------------------------------------------------
    // Sticky status flags
    // -------------------------------------------------
    bit overflow;
    bit underflow;

    // -------------------------------------------------
    // Constructor
    // -------------------------------------------------
    function new(string name="fifo_ref_model");
      super.new(name);
      reset_all();
    endfunction

    // -------------------------------------------------
    // Full reset (power-on reset)
    // -------------------------------------------------
    function void reset_all();
      fifo_q.delete();
      en               = 0;
      drop_on_full     = 0;
      almost_full_th   = 8'd15;
      almost_empty_th  = 8'd1;
      overflow         = 0;
      underflow        = 0;
    endfunction

    // -------------------------------------------------
    // FIFO clear (CTRL soft reset)
    // -------------------------------------------------
    function void clear_fifo();
      fifo_q.delete();
      overflow  = 0;
      underflow = 0;
    endfunction

    // -------------------------------------------------
    // CTRL register write
    // bit[0] = enable
    // bit[1] = clear FIFO
    // bit[2] = drop_on_full
    // -------------------------------------------------
    function void write_ctrl(bit [31:0] data);
      en           = data[0];
      drop_on_full = data[2];

      if (data[1])
        clear_fifo();
    endfunction

    // -------------------------------------------------
    // THRESH register write
    // -------------------------------------------------
    function void write_thresh(bit [31:0] data);
      almost_full_th  = data[7:0];
      almost_empty_th = data[15:8];
    endfunction

    // -------------------------------------------------
    // DATA write (push)
    // -------------------------------------------------
    function void write_data(byte data);
      if (!en)
        return;

      if (fifo_q.size() < DEPTH) begin
        fifo_q.push_back(data);
      end
      else begin
        overflow = 1'b1;

        // DROP mode: overwrite oldest element
        if (drop_on_full) begin
          void'(fifo_q.pop_front());
          fifo_q.push_back(data);
        end
        // else: drop incoming data
      end
    endfunction

    // -------------------------------------------------
    // DATA read (pop)
    // -------------------------------------------------
    function byte read_data();
      byte d;

      if (!en)
        return 8'h00;

      if (fifo_q.size() > 0) begin
        d = fifo_q.pop_front();
      end
      else begin
        underflow = 1'b1;
        d = 8'h00;
      end

      return d;
    endfunction

    // -------------------------------------------------
    // STATUS register
    // Bit mapping (LSB -> MSB):
    // [0] empty
    // [1] full
    // [2] almost_full
    // [3] almost_empty
    // [4] overflow
    // [5] underflow
    // [10:6] count (5 bits)
    // -------------------------------------------------
    function bit [31:0] get_status();
      bit empty, full, afull, aempty;
      int unsigned count;
      bit [4:0] count5;
      bit [31:0] status;

      count  = fifo_q.size();
      count5 = count[4:0];

      empty  = (count == 0);
      full   = (count == DEPTH);
      afull  = (count >= almost_full_th);
      aempty = (count <= almost_empty_th);

      status = {
        21'd0,        // [31:11]
        count5,       // [10:6]
        underflow,    // [5]
        overflow,     // [4]
        aempty,       // [3]
        afull,        // [2]
        full,         // [1]
        empty         // [0]
      };

      `uvm_info("RM",
        $sformatf(
          "STATUS=0x%08h | count=%0d | en=%0b | full=%0b | empty=%0b | afull=%0b | aempty=%0b | ovf=%0b | udf=%0b | drop=%0b",
          status, count, en, full, empty, afull, aempty, overflow, underflow, drop_on_full
        ),
        UVM_MEDIUM
      )

      return status;
    endfunction

  endclass

endpackage : fifo_rm_pkg
