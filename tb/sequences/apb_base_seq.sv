//------------------------------------------------------------------------------
// File: apb_base_seq.sv
// Description: Base APB sequence with helper read/write tasks
//------------------------------------------------------------------------------

class apb_base_seq extends uvm_sequence #(apb_item);

  `uvm_object_utils(apb_base_seq)

  function new(string name="apb_base_seq");
    super.new(name);
  endfunction

  //--------------------------------------------------------------------------
  // APB write helper
  //--------------------------------------------------------------------------
  task automatic apb_write(input bit [7:0] addr, input bit [31:0] data);
    apb_item tr;

    tr = apb_item::type_id::create("tr");
    start_item(tr);

    tr.write = 1'b1;
    tr.addr  = addr;
    tr.wdata = data;

    finish_item(tr);
  endtask

  //--------------------------------------------------------------------------
  // APB read helper
  //--------------------------------------------------------------------------
  task automatic apb_read(input bit [7:0] addr, output bit [31:0] data);
    apb_item tr;

    tr = apb_item::type_id::create("tr");
    start_item(tr);

    tr.write = 1'b0;
    tr.addr  = addr;
    tr.wdata = 32'd0;

    finish_item(tr);

    data = tr.rdata;
  endtask

endclass
