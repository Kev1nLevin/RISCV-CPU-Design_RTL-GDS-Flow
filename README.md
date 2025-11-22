# 🧠 PicoSoC Physical Design – ASAP7 | Cadence Genus + Innovus

This repository contains a **full RTL-to-GDSII physical design flow** for the [PicoSoC](https://github.com/cliffordwolf/picorv32/tree/master/picosoc) SoC implemented using the **ASAP7 7 nm predictive PDK**.  
The flow is scripted for **Cadence Genus (synthesis)** and **Cadence Innovus (place & route)** on a Red Hat–based environment.

---

## 📌 Project Overview

**PicoSoC** is a minimal RISC-V SoC built around PicoRV32, containing:
- RV32IMC CPU core
- Simple SRAM/bootloader
- Memory-mapped peripherals

We took this open-source design and:
1. **Synthesized** it using ASAP7 standard cell libraries.  
2. **Floorplanned, placed, and routed** it in Innovus.  
3. Applied proper **timing constraints** using `.sdc` and `.mmmc` files.  
4. Generated **DEF databases and reports** for density, timing (WNS/TNS), and utilization.

---

## 🧰 Tool Versions

| Tool            | Version     |
|-----------------|------------|
| Cadence Genus   | 23.1       |
| Cadence Innovus | 23.14-s088 |
| ASAP7 PDK       | 4× scaled LEF (2020 release) |

---

## 📂 Repository Structure

```
picosoc-physical-design/
├── rtl/                     # PicoSoC & PicoRV32 Verilog sources
├── scripts/
│   ├── genus.tcl            # Synthesis script for Genus
│   ├── init_picosoc.tcl     # Initial setup script for Innovus
│   ├── innovus.tcl          # P&R flow script for Innovus
│   └── picosoc.mmmc         # Multi-mode multi-corner (MMMC) setup
├── lef/                     # ASAP7 cell LEFs
├── techlef/                 # ASAP7 tech LEF
├── sdc/
│   └── picosoc.sdc          # Timing constraints
├── db/                      # DEF / Innovus databases
├── reports/                 # Genus & Innovus timing/utilization reports
└── README.md
```

---

## ⚡ Physical Design Flow

### 1️⃣ RTL & Synthesis – `genus.tcl`
- Loads RTL files and ASAP7 liberty libraries  
- Defines clock (e.g., 50 MHz) and basic timing constraints  
- Runs synthesis to produce a gate-level netlist  
- Reports area, power, and timing  
- Exports synthesized Verilog netlist for P&R

---

### 2️⃣ Floorplanning – `init_picosoc.tcl`
- Sets up Innovus environment and database paths  
- Imports tech LEF and cell LEFs (tech first!)  
- Defines top module, die/core area, and floorplan parameters  
- Initializes design for placement

---

### 3️⃣ P&R Flow – `innovus.tcl`
- Sources `init_picosoc.tcl`  
- Performs placement, clock tree synthesis, and routing  
- Generates DEF/GDS and timing reports  
- Adjusts floorplan density as needed

---

### 4️⃣ Timing Constraints – `picosoc.sdc` & `picosoc.mmmc`
- `picosoc.sdc` defines clocks, I/O delays, and false paths.  
- `picosoc.mmmc` sets up timing corners and library sets for accurate analysis.

---

## 📸 Layout Snapshots

| Floorplan | Placement | Routing |
|----------|-----------|---------|
| ![floorplan](docs/floorplan.png) | ![placement](docs/placement.png) | ![routing](docs/routing.png) |

---

## 📝 Reports

| Report                     | Description                          |
|----------------------------|---------------------------------------|
| `reports/synthesis_area.rpt` | Area after Genus synthesis          |
| `reports/wns_tns.rpt`       | Worst/Total Negative Slack summary   |
| `reports/utilization.rpt`   | Floorplan density and cell usage    |

---

## 🚀 Future Improvements

- [ ] Complete sign-off with Pegasus DRC/LVS  
- [ ] Add power grid (PG) straps and IR drop analysis  
- [ ] Optimize CTS to improve WNS/TNS  
- [ ] Export final GDSII for tape-out

---

## 📚 References

- [Clifford Wolf’s PicoSoC](https://github.com/cliffordwolf/picorv32/tree/master/picosoc)  
- [ASAP7 Predictive PDK](https://asap.asu.edu/asap/)  
- Cadence Genus & Innovus Documentation

---

## 📝 License

This project uses the **ISC License** from PicoSoC.  
ASAP7 PDK is under its own academic use license.
