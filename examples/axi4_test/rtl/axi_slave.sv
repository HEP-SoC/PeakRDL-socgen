// SPDX-License-Identifier: GPL-3.0-only
// Copyright (c) 2025 CERN
//
// Please retain this header in all redistributions and modifications of the code.

// Stub of the axi_slave IP described in axi_slave.rdl, used to lint the generated SoC

module axi_slave (
    input  wire        clk,
    input  wire        rst,
    output wire        random_sig,
    // AXI slave interface
    input  wire [2:0]  mem_awid_i,
    input  wire [31:0] mem_awaddr_i,
    input  wire [7:0]  mem_awlen_i,
    input  wire [2:0]  mem_awsize_i,
    input  wire [1:0]  mem_awburst_i,
    input  wire        mem_awlock_i,
    input  wire [3:0]  mem_awcache_i,
    input  wire [2:0]  mem_awprot_i,
    input  wire [3:0]  mem_awqos_i,
    input  wire        mem_awvalid_i,
    output wire        mem_awready_o,
    input  wire [31:0] mem_wdata_i,
    input  wire [3:0]  mem_wstrb_i,
    input  wire        mem_wlast_i,
    input  wire        mem_wvalid_i,
    output wire        mem_wready_o,
    output wire [2:0]  mem_bid_o,
    output wire [1:0]  mem_bresp_o,
    output wire        mem_bvalid_o,
    input  wire        mem_bready_i,
    input  wire [2:0]  mem_arid_i,
    input  wire [31:0] mem_araddr_i,
    input  wire [7:0]  mem_arlen_i,
    input  wire [2:0]  mem_arsize_i,
    input  wire [1:0]  mem_arburst_i,
    input  wire        mem_arlock_i,
    input  wire [3:0]  mem_arcache_i,
    input  wire [2:0]  mem_arprot_i,
    input  wire [3:0]  mem_arqos_i,
    input  wire        mem_arvalid_i,
    output wire        mem_arready_o,
    output wire [2:0]  mem_rid_o,
    output wire [31:0] mem_rdata_o,
    output wire [1:0]  mem_rresp_o,
    output wire        mem_rlast_o,
    output wire        mem_rvalid_o,
    input  wire        mem_rready_i
);

    assign random_sig       = 1'b0;
    assign mem_awready_o    = 1'b0;
    assign mem_wready_o     = 1'b0;
    assign mem_bid_o        = 3'b0;
    assign mem_bresp_o      = 2'b0;
    assign mem_bvalid_o     = 1'b0;
    assign mem_arready_o    = 1'b0;
    assign mem_rid_o        = 3'b0;
    assign mem_rdata_o      = 32'b0;
    assign mem_rresp_o      = 2'b0;
    assign mem_rlast_o      = 1'b0;
    assign mem_rvalid_o     = 1'b0;

endmodule
