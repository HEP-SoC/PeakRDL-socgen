// SPDX-License-Identifier: GPL-3.0-only
// Copyright (c) 2025 CERN
//
// Please retain this header in all redistributions and modifications of the code.

// AXI4-Lite to APB bridge with the PeakRDL-socgen port names (<prefix><signal>_<i|o>),
// wrapping the WB2AXIP wb2axip_axil2apb module.

module axil2apb #(
    parameter integer ADDR_WIDTH = 32,
    parameter integer DATA_WIDTH = 32
) (
    input  wire                      S_AXI_ACLK,
    input  wire                      S_AXI_ARESETN,
    input  wire [ADDR_WIDTH-1:0]     S_AXI_awaddr_i,
    input  wire [2:0]                S_AXI_awprot_i,
    input  wire                      S_AXI_awvalid_i,
    output wire                      S_AXI_awready_o,
    input  wire [DATA_WIDTH-1:0]     S_AXI_wdata_i,
    input  wire [(DATA_WIDTH/8)-1:0] S_AXI_wstrb_i,
    input  wire                      S_AXI_wvalid_i,
    output wire                      S_AXI_wready_o,
    output wire [1:0]                S_AXI_bresp_o,
    output wire                      S_AXI_bvalid_o,
    input  wire                      S_AXI_bready_i,
    input  wire [ADDR_WIDTH-1:0]     S_AXI_araddr_i,
    input  wire [2:0]                S_AXI_arprot_i,
    input  wire                      S_AXI_arvalid_i,
    output wire                      S_AXI_arready_o,
    output wire [DATA_WIDTH-1:0]     S_AXI_rdata_o,
    output wire [1:0]                S_AXI_rresp_o,
    output wire                      S_AXI_rvalid_o,
    input  wire                      S_AXI_rready_i,
    output wire                      M_APB_psel_o,
    output wire                      M_APB_penable_o,
    output wire [ADDR_WIDTH-1:0]     M_APB_paddr_o,
    output wire [DATA_WIDTH/8-1:0]   M_APB_pstrb_o,
    output wire                      M_APB_pwrite_o,
    output wire [DATA_WIDTH-1:0]     M_APB_pwdata_o,
    input  wire                      M_APB_pready_i,
    input  wire [DATA_WIDTH-1:0]     M_APB_prdata_i,
    input  wire                      M_APB_pslverr_i
);

    wb2axip_axil2apb #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) u_axil2apb (
        .S_AXI_ACLK      (S_AXI_ACLK),
        .S_AXI_ARESETN   (S_AXI_ARESETN),
        .S_AXI_AWADDR    (S_AXI_awaddr_i),
        .S_AXI_AWPROT    (S_AXI_awprot_i),
        .S_AXI_AWVALID   (S_AXI_awvalid_i),
        .S_AXI_AWREADY   (S_AXI_awready_o),
        .S_AXI_WDATA     (S_AXI_wdata_i),
        .S_AXI_WSTRB     (S_AXI_wstrb_i),
        .S_AXI_WVALID    (S_AXI_wvalid_i),
        .S_AXI_WREADY    (S_AXI_wready_o),
        .S_AXI_BRESP     (S_AXI_bresp_o),
        .S_AXI_BVALID    (S_AXI_bvalid_o),
        .S_AXI_BREADY    (S_AXI_bready_i),
        .S_AXI_ARADDR    (S_AXI_araddr_i),
        .S_AXI_ARPROT    (S_AXI_arprot_i),
        .S_AXI_ARVALID   (S_AXI_arvalid_i),
        .S_AXI_ARREADY   (S_AXI_arready_o),
        .S_AXI_RDATA     (S_AXI_rdata_o),
        .S_AXI_RRESP     (S_AXI_rresp_o),
        .S_AXI_RVALID    (S_AXI_rvalid_o),
        .S_AXI_RREADY    (S_AXI_rready_i),
        .M_APB_PSEL      (M_APB_psel_o),
        .M_APB_PENABLE   (M_APB_penable_o),
        .M_APB_PADDR     (M_APB_paddr_o),
        .M_APB_PSTRB     (M_APB_pstrb_o),
        .M_APB_PWRITE    (M_APB_pwrite_o),
        .M_APB_PWDATA    (M_APB_pwdata_o),
        .M_APB_PREADY    (M_APB_pready_i),
        .M_APB_PRDATA    (M_APB_prdata_i),
        .M_APB_PSLVERR   (M_APB_pslverr_i),
        .M_APB_PPROT     ()
    );

endmodule
