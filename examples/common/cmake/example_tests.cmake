# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

include_guard(GLOBAL)

enable_testing()

#[[
Add the tests of a PeakRDL-socgen example. The tests are run with ctest:

* <project>_generate: generate the SoC with PeakRDL-socgen (fixture of the other tests)
* <project>_golden: compare the generated files with the files in GOLDEN_DIR
* <project>_lint: lint the generated SoC with Verilator (if found), together with the RTL of
  the IP and its dependencies

The <project>_update_golden target copies the generated files to GOLDEN_DIR.

socgen_example_tests(<ip> TOP <top_module> GOLDEN_DIR <dir> [DISABLE_LINT <reason>])
]]
function(socgen_example_tests IP_LIB)
    cmake_parse_arguments(ARG "" "TOP;GOLDEN_DIR;DISABLE_LINT" "" ${ARGN})
    if(ARG_UNPARSED_ARGUMENTS OR NOT ARG_TOP OR NOT ARG_GOLDEN_DIR)
        message(FATAL_ERROR "Usage: socgen_example_tests(<ip> TOP <top_module> GOLDEN_DIR <dir> [DISABLE_LINT <reason>])")
    endif()

    alias_dereference(reallib ${IP_LIB})
    get_target_property(binary_dir ${reallib} BINARY_DIR)
    set(socgen_dir ${binary_dir}/socgen)
    set(generate_target ${reallib}_socgen)

    # Generation, as a fixture so it runs before the tests requiring the generated files
    add_test(NAME ${PROJECT_NAME}_generate
        COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target ${generate_target}
    )
    set_tests_properties(${PROJECT_NAME}_generate PROPERTIES FIXTURES_SETUP ${PROJECT_NAME}_generated)

    # Comparison with the golden files
    add_test(NAME ${PROJECT_NAME}_golden
        COMMAND ${CMAKE_COMMAND}
            -DGENERATED_DIR=${socgen_dir}
            -DGOLDEN_DIR=${ARG_GOLDEN_DIR}
            -P ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/compare_golden.cmake
    )
    set_tests_properties(${PROJECT_NAME}_golden PROPERTIES FIXTURES_REQUIRED ${PROJECT_NAME}_generated)

    add_custom_target(${PROJECT_NAME}_update_golden
        COMMAND ${CMAKE_COMMAND} -E rm -rf ${ARG_GOLDEN_DIR}
        COMMAND ${CMAKE_COMMAND} -E copy_directory ${socgen_dir} ${ARG_GOLDEN_DIR}
        COMMENT "Updating the golden files in ${ARG_GOLDEN_DIR}"
    )
    add_dependencies(${PROJECT_NAME}_update_golden ${generate_target})

    # Lint of the generated SoC with the RTL of all the IPs
    find_program(VERILATOR_EXECUTABLE verilator)
    if(NOT VERILATOR_EXECUTABLE)
        message(STATUS "Verilator not found, ${PROJECT_NAME}_lint test not added")
        return()
    endif()
    # Verilator configuration files (e.g., lint waivers) must come before the sources
    get_ip_sources(rtl_sources ${reallib} VERILATOR_CFG SYSTEMVERILOG VERILOG)
    add_test(NAME ${PROJECT_NAME}_lint
        COMMAND ${VERILATOR_EXECUTABLE} --lint-only --top-module ${ARG_TOP} ${rtl_sources}
    )
    set_tests_properties(${PROJECT_NAME}_lint PROPERTIES FIXTURES_REQUIRED ${PROJECT_NAME}_generated)
    if(ARG_DISABLE_LINT)
        message(STATUS "${PROJECT_NAME}_lint test disabled: ${ARG_DISABLE_LINT}")
        set_tests_properties(${PROJECT_NAME}_lint PROPERTIES DISABLED TRUE)
    endif()
endfunction()
