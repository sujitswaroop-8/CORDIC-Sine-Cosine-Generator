# CORDIC-Based Sine and Cosine Generator (Verilog HDL)

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Algorithm](https://img.shields.io/badge/Algorithm-CORDIC-orange)
![Simulator](https://img.shields.io/badge/Simulator-Icarus%20Verilog-green)
![Waveform](https://img.shields.io/badge/Waveform-GTKWave-lightgrey)

A hardware implementation of a **Sine and Cosine generator using the CORDIC (COordinate Rotation DIgital Computer) algorithm**, written in Verilog HDL.

The design uses an iterative **shift-and-add** architecture, so sine and cosine are computed **without hardware multipliers** or complex mathematical units. An FSM-based controller sequences the computation, and an arctangent lookup table (ROM) supplies the angular constants for each iteration.

---

## Table of Contents

- [Key Features](#key-features)
- [CORDIC Algorithm](#cordic-algorithm)
- [Architecture](#architecture)
- [Design Parameters](#design-parameters)
- [Number Formats](#number-formats)
- [Verification and Simulation](#verification-and-simulation)
- [Results and Accuracy Analysis](#results-and-accuracy-analysis)
- [Getting Started](#getting-started)
- [Repository Structure](#repository-structure)
- [Tools Used](#tools-used)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Key Features

- FSM-based iterative CORDIC architecture
- Shift-and-add operations for efficient hardware computation
- Fixed-point arithmetic using **Q14** representation
- Angle resolution of **1/256 degree**
- Arctangent lookup table (ROM) for predefined angular constants
- Configurable iteration count (**8 or 12 iterations**)
- Sine and cosine computation over **-180° to +180°**
- Self-checking Verilog testbench
- Accuracy analysis against mathematical reference values

---

## CORDIC Algorithm

CORDIC is an iterative algorithm that computes trigonometric functions through repeated rotations of a coordinate vector. Instead of multipliers, it relies only on:

- Addition and subtraction
- Bitwise shifting
- Lookup-table-based angular constants

### Rotation-Mode Equations

```text
X(i+1) = X(i) - d(i) × (Y(i) >>> i)
Y(i+1) = Y(i) + d(i) × (X(i) >>> i)
Z(i+1) = Z(i) - d(i) × atan(2^-i)
```

Where:

| Symbol | Meaning |
|---|---|
| `X`, `Y` | Coordinate values (converge to cosine and sine) |
| `Z` | Remaining residual angle |
| `d(i)` | Rotation direction (+1 or -1), determined by the sign of `Z` |
| `atan(2^-i)` | Constant read from the Arctangent ROM |

A predefined **CORDIC gain compensation factor** (K ≈ 0.6073) is applied to the initial X-coordinate so the final sine and cosine outputs are correctly scaled.

---

## Architecture

### 1. FSM Controller

Controls the overall computation through three states:

| State | Description |
|---|---|
| `IDLE` | Waits for the start signal and initializes the computation |
| `COMPUTE` | Performs the iterative CORDIC calculations (shift, add/subtract, angle update) |
| `DONE` | Asserts the `done` signal to indicate completion |

### 2. Arctangent ROM

Stores the predefined values of `atan(2^-i)`. The constants are addressed by the iteration index and used to update the residual angle in every iteration.

### 3. Iterative CORDIC Datapath

Performs the coordinate rotations using shift-and-add operations. **One CORDIC iteration executes per clock cycle**, progressively converging toward the required sine and cosine values.

### 4. Fixed-Point Arithmetic

Coordinate values use Q14 representation. See [Number Formats](#number-formats).

### 5. Angle Representation

The input angle is an integer in units of 1/256 degree, allowing fractional-angle precision with purely integer arithmetic in the RTL.

---

## Design Parameters

| Parameter | Description |
|---|---|
| Algorithm | CORDIC Rotation Mode |
| HDL | Verilog |
| Architecture | Iterative, FSM-based |
| Coordinate Format | Q14 |
| Coordinate Width | 16 bits (signed) |
| Angle Resolution | 1/256 degree |
| Input Range | -180° to +180° |
| Iterations | 8 / 12 |
| Output | Sine and Cosine |
| Throughput | One iteration per clock cycle |

---

## Number Formats

**Coordinate / output values (Q14, signed 16-bit):**

```text
Actual Value = Fixed-Point Value / 2^14
```

**Input angle (signed, units of 1/256 degree):**

```text
Internal Angle = Actual Angle × 256
```

**Example:** an input of 30° is applied as `30 × 256 = 7680`. An output of `8192` corresponds to `8192 / 16384 = 0.5`.

---

## Verification and Simulation

A self-checking testbench verifies the design. It:

1. Generates clock and reset signals
2. Applies the start signal
3. Tests input angles across -180° to +180°
4. Computes reference sine and cosine values using mathematical functions
5. Converts the RTL fixed-point outputs into real values
6. Compares actual outputs against the reference values
7. Evaluates the numerical error

### Simulation Configurations

- 12 iterations for higher accuracy
- 8 iterations for comparison
- Full angular sweep from -180° to +180°

### Waveform Signals

The simulation waveform includes:

- Actual angle and internal angle representation
- Reference sine and cosine
- Actual sine and cosine
- Fixed-point sine and cosine outputs
- FSM state
- `start` and `done` signals
- Error signals for sine and cosine

---

## Results and Accuracy Analysis

The design was functionally verified against mathematical reference values. The simulations show how the number of CORDIC iterations affects accuracy: **the 12-iteration configuration provides greater numerical precision than the 8-iteration configuration.**

As a rough guide, CORDIC error shrinks by about half with each additional iteration, and the Q14 format has a resolution of 1/16384 ≈ 6.1 × 10⁻⁵.

### Simulation Screenshots

<!-- Replace with your actual screenshots after running the simulation -->

| Waveform | Output Results | Error Analysis |
|---|---|---|
| ![Waveform](simulation/waveform.png) | ![Output](simulation/output_results.png) | ![Error](simulation/error_analysis.png) |

### Measured Error

<!-- Fill in with your measured values -->

| Configuration | Max Sine Error | Max Cosine Error |
|---|---|---|
| 8 iterations | _TBD_ | _TBD_ |
| 12 iterations | _TBD_ | _TBD_ |

---

## Getting Started

### Prerequisites

- [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [GTKWave](https://gtkwave.sourceforge.net/) (for viewing waveforms)

### Clone the Repository

```bash
git clone https://github.com/<your-username>/CORDIC-Sine-Cosine-Generator.git
cd CORDIC-Sine-Cosine-Generator
```

### Compile and Run

```bash
iverilog -o cordic_sim rtl/cordic.v testbench/tb_cordic_sincos.v
vvp cordic_sim
```

### View Waveforms

If the testbench dumps a VCD file (e.g., `dump.vcd`):

```bash
gtkwave dump.vcd
```

### Run Online

The design can also be simulated on [EDA Playground](https://edaplayground.com/) by pasting `cordic.v` and `tb_cordic_sincos.v` and selecting Icarus Verilog.

---

## Repository Structure

```text
CORDIC-Sine-Cosine-Generator/
│
├── rtl/
│   └── cordic.v
│
├── testbench/
│   └── tb_cordic_sincos.v
│
├── simulation/
│   ├── waveform.png
│   ├── output_results.png
│   └── error_analysis.png
│
├── README.md
└── .gitignore
```

---

## Tools Used

- Verilog HDL
- EDA Playground
- Icarus Verilog
- GTKWave

---

## Future Improvements

- Pipelined CORDIC architecture for higher throughput
- Optimization of hardware resource utilization
- Extension to additional trigonometric functions
- FPGA implementation and hardware validation
- Further optimization of fixed-point precision and iteration count

---

## Author

**Sujit Swaroop**
B.Tech – Electronics and Communication Engineering
Motilal Nehru National Institute of Technology Allahabad (MNNIT Allahabad)

**Domain:** Digital Design | RTL Design | Verilog HDL
