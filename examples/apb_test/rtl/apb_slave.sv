// SPDX-License-Identifier: GPL-3.0-only
// Copyright (c) 2025 CERN
//
// Please retain this header in all redistributions and modifications of the code.

// Stub of the apb_slave IP described in apb_slave.rdl, used to lint the generated SoC

module apb_slave (
    input  wire        clkA,
    input  wire        clkB,
    input  wire        clkC,
    input  wire        rst,
    output wire        random_sig,
    // APB slave interface
    input  wire        mem_psel_i,
    input  wire        mem_penable_i,
    input  wire [31:0] mem_paddr_i,
    input  wire [3:0]  mem_pstrb_i,
    input  wire        mem_pwrite_i,
    input  wire [31:0] mem_pwdata_i,
    output wire        mem_pready_o,
    output wire [31:0] mem_prdata_o,
    output wire        mem_pslverr_o
);

    assign random_sig    = 1'b0;
    assign mem_pready_o  = 1'b1;
    assign mem_prdata_o  = 32'b0;
    assign mem_pslverr_o = 1'b0;

endmodule
