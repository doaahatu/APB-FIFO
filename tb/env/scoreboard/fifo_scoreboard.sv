//------------------------------------------------------------------------------
// File: fifo_scoreboard.sv
// Description: Scoreboard comparing DUT vs reference model
//------------------------------------------------------------------------------

import uvm_pkg::*;
`include "uvm_macros.svh"

class fifo_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(fifo_scoreboard)

  // Analysis implementation
  uvm_analysis_imp #(apb_item, fifo_scoreboard) ap;

  // Reference model
  fifo_ref_model fifo_rm;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  //--------------------------------------------------------------------------
  // Build phase
  //--------------------------------------------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo_rm = fifo_ref_model::type_id::create("fifo_rm");
  endfunction

  //--------------------------------------------------------------------------
  // Receive transaction from monitor
  //--------------------------------------------------------------------------
  function void write(apb_item tr);

    case (tr.addr[7:0])

      // CTRL register
      8'h00: fifo_rm.write_ctrl(tr.wdata);

      // THRESH register
      8'h04: fifo_rm.write_thresh(tr.wdata);

      // DATA register
      8'h0C: begin
        if (tr.write) begin
          fifo_rm.write_data(tr.wdata[7:0]);
        end
        else begin
          byte exp;
          exp = fifo_rm.read_data();

          if (tr.rdata[7:0] !== exp) begin
            `uvm_error("SB",
              $sformatf("DATA mismatch: EXP=0x%02h ACT=0x%02h",
                        exp, tr.rdata[7:0]))
          end
        end
      end

      // STATUS register
      8'h08: begin
        bit [31:0] exp_status;
        exp_status = fifo_rm.get_status();

        if (tr.rdata !== exp_status) begin
          `uvm_error("SB",
            $sformatf("STATUS mismatch:\nEXP=0x%08h\nACT=0x%08h",
                      exp_status, tr.rdata))
        end
      end

      default: ; // ignore unmapped addresses
    endcase

  endfunction

endclass
