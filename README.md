# PeakRDL SoCGen

> [!WARNING]
> This repository is no longer actively developed or maintained. Issues and pull requests may not be addressed.

This folder contains the source code for the PeakRDL SoCGen project. The project is designed to generate System-on-Chip (SoC) interconnects (standard buses and miscellaneous connections).

## Folder Structure

    ./peakrdl-socgen
    ├── examples
    ├── src
    │   └── peakrdl_socgen
    │       ├── rdl
    │       ├── templates
    │       └── *.py
    ├── CHANGELOG
    ├── LICENSE
    ├── README.md
    └── pyproject.toml

## Getting Started

To get started with the PeakRDL SoCGen project, follow these steps to test the examples:

```sh
git clone https://github.com/HEP-SoC/PeakRDL-socgen.git
cd PeakRDL-socgen/examples/apb_test
cmake -S . -B build
ctest --test-dir build --output-on-failure
```

The configuration step creates a Python virtual environment with this plugin installed and fetches [SoCMake](https://github.com/HEP-SoC/SoCMake). The tests generate the SoC files in `build/socgen`, compare them with the golden files in `golden`, and lint them with [Verilator](https://www.veripool.org/verilator/) when it is installed. The AXI4 example works the same way from `examples/axi4_test`.

To only generate the SoC files, build the generation target, for example `cmake --build build --target cern__ip__apb_soc__0.0.1_socgen`. When a change of the generated files is expected, update the golden files with `cmake --build build --target apb_soc_update_golden` and review the diff.

The SystemRDL and RTL files of the interconnects used by the examples are provided in `examples/common/ips`. The `rtl` folder of each example contains stubs of its IPs, used to lint the generated SoC.

## License

This project is licensed under the GPL-3 License. See the [LICENSE](LICENSE) file for details.
