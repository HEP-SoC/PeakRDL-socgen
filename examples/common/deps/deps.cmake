# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

option(UPDATE_PYTHON_DEPS "Force update dependencies" OFF)
option(DEPS_USE_VENV "Create a Python virtual environment and install dependencies locally" ON)
option(UPDATE_DEPS "Update all of the dependencies, CPM packages and Python" OFF)

include("${CMAKE_CURRENT_LIST_DIR}/venv.cmake")

set(FETCHCONTENT_BASE_DIR ${CMAKE_CURRENT_LIST_DIR}/_deps CACHE INTERNAL "")
set(CPM_DOWNLOAD_VERSION 0.38.1)             # Define CPM version to be downloaded
include(${CMAKE_CURRENT_LIST_DIR}/CPM.cmake) # Include the CPM.cmake downloader

CPMAddPackage(
    NAME SoCMake
    GIT_TAG 7c9ff714b91ac6121bff117745b433c5477adfbb # master
    GIT_REPOSITORY "https://github.com/HEP-SoC/SoCMake.git"
)

# SoCgen base properties and interconnect interfaces used by the examples
include("${CMAKE_CURRENT_LIST_DIR}/../ips/socgen_ips.cmake")
