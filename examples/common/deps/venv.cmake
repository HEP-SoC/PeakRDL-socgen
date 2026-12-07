# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

# Create a Python virtual environment with the examples dependencies and this plugin installed.
# The venv is (re)created when it does not exist or when requirements.txt or the plugin
# pyproject.toml changes.

# Minimum Python version, must match requires-python in pyproject.toml
set(PYTHON_MIN_VERSION 3.11)

option(DEPS_USE_VENV "Create a Python virtual environment and install dependencies locally" ON)

if(NOT DEPS_USE_VENV)
    # Use the Python interpreter found on the system, the dependencies must already be installed
    find_package(Python3 ${PYTHON_MIN_VERSION} COMPONENTS Interpreter REQUIRED)
    return()
endif()

set(VENV_DIR "${CMAKE_CURRENT_LIST_DIR}/_deps/.venv")
set(VENV_PYTHON "${VENV_DIR}/bin/python")
set(REQUIREMENTS "${CMAKE_CURRENT_LIST_DIR}/requirements.txt")
set(PYPROJECT "${CMAKE_CURRENT_LIST_DIR}/../../../pyproject.toml")
set(REQUIREMENTS_STAMP "${VENV_DIR}/requirements.sha256")

file(SHA256 "${REQUIREMENTS}" REQUIREMENTS_HASH)
file(SHA256 "${PYPROJECT}" PYPROJECT_HASH)
string(APPEND REQUIREMENTS_HASH "${PYPROJECT_HASH}")
if(EXISTS "${REQUIREMENTS_STAMP}")
    file(READ "${REQUIREMENTS_STAMP}" INSTALLED_HASH)
endif()

# (Re)create the venv from scratch when it does not exist or when the dependencies changed.
# Upgrading packages in place is not reliable (e.g., peakrdl 1.1.0 to 1.5.0 breaks the peakrdl package).
if(NOT REQUIREMENTS_HASH STREQUAL INSTALLED_HASH)
    message(STATUS "Creating Python virtual environment in ${VENV_DIR}")
    file(REMOVE_RECURSE "${VENV_DIR}")
    # Forget the venv interpreter cached by a previous configuration to find the system one
    unset(Python3_EXECUTABLE CACHE)
    find_package(Python3 ${PYTHON_MIN_VERSION} COMPONENTS Interpreter REQUIRED)
    execute_process(
        COMMAND "${Python3_EXECUTABLE}" -m venv "${VENV_DIR}"
        COMMAND_ERROR_IS_FATAL ANY
    )
    execute_process(
        COMMAND "${VENV_PYTHON}" -m pip install --upgrade pip
        COMMAND_ERROR_IS_FATAL ANY
    )
    # Install the requirements and this repository as the PeakRDL-socgen plugin
    execute_process(
        COMMAND "${VENV_PYTHON}" -m pip install
            -r "${REQUIREMENTS}"
            -e "${CMAKE_CURRENT_LIST_DIR}/../../.."
        COMMAND_ERROR_IS_FATAL ANY
    )
    file(WRITE "${REQUIREMENTS_STAMP}" "${REQUIREMENTS_HASH}")
endif()

# Always point to the venv interpreter, even if a previous configuration cached another one
set(Python3_EXECUTABLE "${VENV_PYTHON}" CACHE FILEPATH "Path to Python3 interpreter" FORCE)
# find_package() above sets a normal variable that would hide the cache entry
set(Python3_EXECUTABLE "${VENV_PYTHON}")

# Rerun the configuration when the dependencies change
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${REQUIREMENTS}" "${PYPROJECT}")
