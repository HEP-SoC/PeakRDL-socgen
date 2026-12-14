// SPDX-License-Identifier: GPL-3.0-only
// Copyright (c) 2025 CERN
//
// Please retain this header in all redistributions and modifications of the code.

// Stub of the apb_master IP described in apb_master.rdl, used to lint the generated SoC

module apb_master (
    // APB master interface
    output wire        data_psel_o,
    output wire        data_penable_o,
    output wire [31:0] data_paddr_o,
    output wire [3:0]  data_pstrb_o,
    output wire        data_pwrite_o,
    output wire [31:0] data_pwdata_o,
    input  wire        data_pready_i,
    input  wire [31:0] data_prdata_i,
    input  wire        data_pslverr_i
);

    assign data_psel_o    = 1'b0;
    assign data_penable_o = 1'b0;
    assign data_paddr_o   = 32'b0;
    assign data_pstrb_o   = 4'b0;
    assign data_pwrite_o  = 1'b0;
    assign data_pwdata_o  = 32'b0;

endmodule
