//------------------------------------------------------------------------------
// File: tb_top.sv
// Description: Top-level testbench
//------------------------------------------------------------------------------

//`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import apb_pkg::*;

module tb_top;

  //--------------------------------------------------------------------------
  // Clock & Reset
  //--------------------------------------------------------------------------
  logic PCLK;
  logic PRESETn;

  initial begin
    PCLK = 0;
    forever #5 PCLK = ~PCLK; // 100 MHz
  end

  initial begin
    PRESETn = 0;
    repeat (5) @(posedge PCLK);
    PRESETn = 1;
  end

  //--------------------------------------------------------------------------
  // APB Interface
  //--------------------------------------------------------------------------
  apb_if apb_if_i (
    .PCLK    (PCLK),
    .PRESETn (PRESETn)
  );

  //--------------------------------------------------------------------------
  // DUT
  //--------------------------------------------------------------------------
  apb_sync_fifo dut (
    .PCLK     (PCLK),
    .PRESETn  (PRESETn),
    .PSEL     (apb_if_i.PSEL),
    .PENABLE  (apb_if_i.PENABLE),
    .PWRITE   (apb_if_i.PWRITE),
    .PADDR    (apb_if_i.PADDR),
    .PWDATA   (apb_if_i.PWDATA),
    .PRDATA   (apb_if_i.PRDATA),
    .PREADY   (apb_if_i.PREADY),
    .PSLVERR  (apb_if_i.PSLVERR)
  );

  //--------------------------------------------------------------------------
  // UVM Startup
  //--------------------------------------------------------------------------
  initial begin
    // Set virtual interfaces
    uvm_config_db#(virtual apb_if.DRV)::set(
      null, "uvm_test_top.env.apb_ag.drv", "vif", apb_if_i
    );

    uvm_config_db#(virtual apb_if.MON)::set(
      null, "uvm_test_top.env.apb_ag.mon", "vif", apb_if_i
    );

    // Start UVM
    run_test("overflow_test");
  end

endmodule
