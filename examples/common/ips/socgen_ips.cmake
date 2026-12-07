# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

# Local copies of the SystemRDL files needed by the examples.
# Only the SystemRDL descriptions are provided, the examples only generate the SoC.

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
ip_sources(${IP} SYSTEMRDL
    ${CMAKE_CURRENT_LIST_DIR}/apb/apb_intf.rdl
)
ip_sources(${IP} SYSTEMRDL_SOCGEN
    ${CMAKE_CURRENT_LIST_DIR}/apb/apb_intf.rdl
    ${CMAKE_CURRENT_LIST_DIR}/apb/apb_intf_node.rdl
    ${CMAKE_CURRENT_LIST_DIR}/apb/apb_interconnect.rdl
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
ip_sources(${IP} SYSTEMRDL
    ${CMAKE_CURRENT_LIST_DIR}/axi/axi_intf.rdl
)
ip_sources(${IP} SYSTEMRDL_SOCGEN
    ${CMAKE_CURRENT_LIST_DIR}/axi/axi_intf.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/axi_intf_node.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/axi_interconnect.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/axi2axil.rdl
    ${CMAKE_CURRENT_LIST_DIR}/axi/axil2apb.rdl
)
ip_link(${IP}
    cern::socgen::apb
)
