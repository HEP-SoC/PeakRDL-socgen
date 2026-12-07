# PeakRDL SoCGen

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
    └── setup.py

## Getting Started

To get started with the PeakRDL SoCGen project, follow these steps to test the examples:

```sh
git clone https://github.com/HEP-SoC/PeakRDL-socgen.git
cd PeakRDL-socgen/examples/apb_test
cmake -S . -B build
cmake --build build --target cern__ip__apb_soc__0.0.1_socgen
```

The configuration step creates a Python virtual environment with this plugin installed and fetches [SoCMake](https://github.com/HEP-SoC/SoCMake). The build step generates the SoC files in `build/socgen`. The AXI example works the same way from `examples/axi_test` with the `cern__ip__axi_soc__0.0.1_socgen` target.

The SystemRDL files describing the interconnects used by the examples are provided in `examples/common/ips`.

## License

This project is licensed under the GPL-3 License. See the [LICENSE](LICENSE) file for details.
