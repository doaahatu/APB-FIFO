//------------------------------------------------------------------------------
// File: apb_item.sv
// Description: APB transaction (sequence item)
//------------------------------------------------------------------------------

class apb_item extends uvm_sequence_item;

  // Transaction fields
  rand bit        write;        // 1 = write, 0 = read
  rand bit [7:0]  addr;
  rand bit [31:0] wdata;

  // Response fields captured by driver/monitor
  bit [31:0] rdata;
  bit        slverr;

  // simple constraints for address alignment
  constraint c_align {
    // Our register map uses 0x00,0x04,0x08,0x0C
    addr inside {8'h00, 8'h04, 8'h08, 8'h0C};
  }

  `uvm_object_utils_begin(apb_item)
    `uvm_field_int(write , UVM_ALL_ON)
    `uvm_field_int(addr  , UVM_ALL_ON)
    `uvm_field_int(wdata , UVM_ALL_ON)
    `uvm_field_int(rdata , UVM_ALL_ON)
    `uvm_field_int(slverr, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name="apb_item");
    super.new(name);
  endfunction

endclass
