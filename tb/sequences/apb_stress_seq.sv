class apb_stress_seq extends uvm_sequence #(apb_item);
  `uvm_object_utils(apb_stress_seq)

  // --------------------------------------------------
  // Local register address definitions
  // --------------------------------------------------
  localparam bit [31:0] CTRL_REG   = 32'h00;
  localparam bit [31:0] STATUS_REG = 32'h04;
  localparam bit [31:0] DATA_REG   = 32'h08;

  apb_item req;
  int unsigned num_ops = 200;
  bit do_write, do_read;
  bit [31:0] wdata;

  function new(string name = "apb_stress_seq");
    super.new(name);
  endfunction

  // --------------------------------------------------
  // APB WRITE
  // --------------------------------------------------
  task write_reg(bit [31:0] addr, bit [31:0] data);
    req = apb_item::type_id::create("req");
    start_item(req);
    req.addr  = addr;
    req.wdata = data;
    req.write = 1;
    finish_item(req);
  endtask

  // --------------------------------------------------
  // APB READ
  // --------------------------------------------------
  task read_reg(bit [31:0] addr);
    req = apb_item::type_id::create("req");
    start_item(req);
    req.addr  = addr;
    req.write = 0;
    finish_item(req);
  endtask

  // --------------------------------------------------
  // BODY
  // --------------------------------------------------
  task body();
    `uvm_info("STRESS_SEQ", "Starting APB stress sequence", UVM_MEDIUM)

    // Enable FIFO
    write_reg(CTRL_REG, 32'h1);

    repeat (num_ops) begin
      do_write = $urandom_range(0,1);
      do_read  = $urandom_range(0,1);

      if (!do_write && !do_read)
        do_write = 1;

      if (do_write) begin
        wdata = $urandom_range(0,255);
        write_reg(DATA_REG, wdata);
      end

      if (do_read)
        read_reg(DATA_REG);

      if ($urandom_range(0,3) == 0)
        read_reg(STATUS_REG);

      #10;
    end

    read_reg(STATUS_REG);

    `uvm_info("STRESS_SEQ", "Stress sequence completed", UVM_MEDIUM)
  endtask

endclass
