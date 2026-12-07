# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

# Local copies of the SystemRDL and RTL files of the interconnects used by the examples.
# They come from the socgen_interconnects repository (v1.3.0). The AXI RTL comes from the
# WB2AXIP project (Apache 2.0 license, see the file headers).

include_guard(GLOBAL)

# SoCgen user defined properties
add_ip(base
    VENDOR cern
    LIBRARY socgen
    VERSION 0.0.5
)
ip_sources(${IP} SYSTEMRDL
    ${CMAKE_CURRENT_LIST_DIR}/base/socgen_props.rdl
)
ip_sources(${IP} SYSTEMRDL_SOCGEN
    ${CMAKE_CURRENT_LIST_DIR}/base/socgen_props.rdl
)

# APB interconnect
add_ip(apb
    VENDOR cern
    LIBRARY socgen
    VERSION 1.3.0
)
ip_sources(${IP} SYSTEMVERILOG
    ${CMAKE_CURRENT_LIST_DIR}/apb/rtl/mux_onehot.sv
    ${CMAKE_CURRENT_LIST_DIR}/apb/rtl/apb_interconnect.sv
)
ip_sources(${IP} SYSTEMRDL
    ${CMAKE_CURRENT_LIST_DIR}/apb/rdl/apb_intf.rdl
)
ip_sources(${IP} SYSTEMRDL_SOCGEN
    ${CMAKE_CURRENT_LIST_DIR}/apb/rdl/apb_intf.rdl
    ${CMAKE_CURRENT_LIST_DIR}/apb/rdl/apb_intf_node.rdl
    ${CMAKE_CURRENT_LIST_DIR}/apb/rdl/apb_interconnect.rdl
)
ip_link(${IP}
    cern::socgen::base
)

# AXI and AXI-Lite interconnect with APB bridge
add_ip(axi
    VENDOR cern
    LIBRARY socgen
    VERSION 1.3.0
)
ip_sources(${IP} VERILOG
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/sfifo.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/skidbuffer.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/addrdecode.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/axi_addr.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/axil2apb.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/axi2axilite.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/axi2axil.v
    ${CMAKE_CURRENT_LIST_DIR}/axi/rtl/axi_interconnect.v
)
ip_sources(${IP} SYSTEMRDL
    ${CMAKE_CURRENT_LIST_DIR}/axi/rdl/axi_intf.rdl
)
ip_sources(${IP} SYSTEMRDL_SOCGEN
    ${CMAKE_CURRENT_LIST_DIR}/axi/rdl/axi_intf.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/rdl/axi_intf_node.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/rdl/axi_interconnect.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/rdl/axi2axil.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/rdl/axil2apb.rdl
)
ip_link(${IP}
    cern::socgen::apb
)
