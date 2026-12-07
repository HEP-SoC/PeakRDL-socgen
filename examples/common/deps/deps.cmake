# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

include("${CMAKE_CURRENT_LIST_DIR}/venv.cmake")

set(FETCHCONTENT_BASE_DIR ${CMAKE_CURRENT_LIST_DIR}/_deps CACHE INTERNAL "")
set(CPM_DOWNLOAD_VERSION 0.38.1)             # Define CPM version to be downloaded
include(${CMAKE_CURRENT_LIST_DIR}/CPM.cmake) # Include the CPM.cmake downloader

CPMAddPackage(
    NAME SoCMake
    GIT_TAG v1.1.0
    GIT_REPOSITORY "https://github.com/HEP-SoC/SoCMake.git"
)

# SoCgen base properties and interconnect interfaces used by the examples
include("${CMAKE_CURRENT_LIST_DIR}/../ips/socgen_ips.cmake")
