// SPDX-License-Identifier: GPL-3.0-only
// Copyright (c) 2025 CERN
//
// Please retain this header in all redistributions and modifications of the code.

// Stub of the axi_master IP described in axi_master.rdl, used to lint the generated SoC

module axi_master (
    input  wire        clk,
    input  wire        rstn,
    // AXI master interface
    output wire [2:0]  data_awid_o,
    output wire [31:0] data_awaddr_o,
    output wire [7:0]  data_awlen_o,
    output wire [2:0]  data_awsize_o,
    output wire [1:0]  data_awburst_o,
    output wire        data_awlock_o,
    output wire [3:0]  data_awcache_o,
    output wire [2:0]  data_awprot_o,
    output wire [3:0]  data_awqos_o,
    output wire        data_awvalid_o,
    input  wire        data_awready_i,
    output wire [31:0] data_wdata_o,
    output wire [3:0]  data_wstrb_o,
    output wire        data_wlast_o,
    output wire        data_wvalid_o,
    input  wire        data_wready_i,
    input  wire [2:0]  data_bid_i,
    input  wire [1:0]  data_bresp_i,
    input  wire        data_bvalid_i,
    output wire        data_bready_o,
    output wire [2:0]  data_arid_o,
    output wire [31:0] data_araddr_o,
    output wire [7:0]  data_arlen_o,
    output wire [2:0]  data_arsize_o,
    output wire [1:0]  data_arburst_o,
    output wire        data_arlock_o,
    output wire [3:0]  data_arcache_o,
    output wire [2:0]  data_arprot_o,
    output wire [3:0]  data_arqos_o,
    output wire        data_arvalid_o,
    input  wire        data_arready_i,
    input  wire [2:0]  data_rid_i,
    input  wire [31:0] data_rdata_i,
    input  wire [1:0]  data_rresp_i,
    input  wire        data_rlast_i,
    input  wire        data_rvalid_i,
    output wire        data_rready_o
);

    assign data_awid_o      = 3'b0;
    assign data_awaddr_o    = 32'b0;
    assign data_awlen_o     = 8'b0;
    assign data_awsize_o    = 3'b0;
    assign data_awburst_o   = 2'b0;
    assign data_awlock_o    = 1'b0;
    assign data_awcache_o   = 4'b0;
    assign data_awprot_o    = 3'b0;
    assign data_awqos_o     = 4'b0;
    assign data_awvalid_o   = 1'b0;
    assign data_wdata_o     = 32'b0;
    assign data_wstrb_o     = 4'b0;
    assign data_wlast_o     = 1'b0;
    assign data_wvalid_o    = 1'b0;
    assign data_bready_o    = 1'b0;
    assign data_arid_o      = 3'b0;
    assign data_araddr_o    = 32'b0;
    assign data_arlen_o     = 8'b0;
    assign data_arsize_o    = 3'b0;
    assign data_arburst_o   = 2'b0;
    assign data_arlock_o    = 1'b0;
    assign data_arcache_o   = 4'b0;
    assign data_arprot_o    = 3'b0;
    assign data_arqos_o     = 4'b0;
    assign data_arvalid_o   = 1'b0;
    assign data_rready_o    = 1'b0;

endmodule
