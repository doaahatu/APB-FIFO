//------------------------------------------------------------------------------
// File: apb_if.sv
// Description: APB3 interface for DUT connection and TB access
//------------------------------------------------------------------------------

interface apb_if #(
  parameter ADDR_WIDTH = 32,
  parameter DATA_WIDTH = 32
)(
  input logic PCLK,
  input logic PRESETn
);

  // -------------------------
  // APB Signals
  // -------------------------
  logic                   PSEL;
  logic                   PENABLE;
  logic                   PWRITE;
  logic [ADDR_WIDTH-1:0]  PADDR;
  logic [DATA_WIDTH-1:0]  PWDATA;
  logic [DATA_WIDTH-1:0]  PRDATA;
  logic                   PREADY;
  logic                   PSLVERR;

  // -------------------------
  // Clocking Blocks
  // -------------------------
  clocking cb_drv @(posedge PCLK);
    output PSEL, PENABLE, PWRITE, PADDR, PWDATA;
    input  PRDATA, PREADY, PSLVERR;
  endclocking

  clocking cb_mon @(posedge PCLK);
    input PSEL, PENABLE, PWRITE, PADDR, PWDATA;
    input PRDATA, PREADY, PSLVERR;
  endclocking

  // -------------------------
  // Tasks
  // -------------------------
  task drive_idle();
    cb_drv.PSEL    <= 1'b0;
    cb_drv.PENABLE <= 1'b0;
    cb_drv.PWRITE  <= 1'b0;
    cb_drv.PADDR   <= '0;
    cb_drv.PWDATA  <= '0;
  endtask

  task apply_reset(int cycles = 5);
    drive_idle();
    repeat (cycles) @(posedge PCLK);
  endtask

  // -------------------------
  // Modports
  // -------------------------
  modport DRV (
    clocking cb_drv,
    input    PCLK,
    input    PRESETn,
    import   drive_idle,
    import   apply_reset
  );

  modport MON (
    clocking cb_mon,
    input    PCLK,
    input    PRESETn
  );

endinterface
