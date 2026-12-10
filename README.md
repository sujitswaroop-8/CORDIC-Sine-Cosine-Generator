# CORDIC-Based Sine and Cosine Generator (Verilog HDL)

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Algorithm](https://img.shields.io/badge/Algorithm-CORDIC-orange)
![Tool](https://img.shields.io/badge/Tool-Xilinx%20Vivado-red)
![Accuracy](https://img.shields.io/badge/Max%20Error%20(12%20iter)-0.00068-brightgreen)

A hardware implementation of a **Sine and Cosine generator using the CORDIC (COordinate Rotation DIgital Computer) algorithm**, written in Verilog HDL and simulated in **Xilinx Vivado**.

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
- Self-checking Verilog testbench verified in Vivado
- Accuracy analysis against mathematical reference values (361 angles tested)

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
| Latency | 10 clock cycles (8 iterations) / 14 clock cycles (12 iterations) |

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

A self-checking testbench was simulated in **Vivado** to verify the design. It:

1. Generates clock and reset signals
2. Applies the start signal
3. Tests input angles across -180° to +180° (361 angles, 1° steps)
4. Computes reference sine and cosine values using mathematical functions
5. Converts the RTL fixed-point outputs into real values
6. Compares actual outputs against the reference values
7. Evaluates the numerical error against a **0.002 tolerance**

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

The design was verified against mathematical reference values for all **361 test angles** (-180° to +180° in 1° steps), with a target tolerance of **0.002**.

### Accuracy and Performance Comparison

| Performance Metric | 8 Iterations | 12 Iterations |
|---|---|---|
| Maximum cosine error | 0.007443699 | 0.0006223892 |
| Maximum sine error | 0.007321629 | 0.0006834244 |
| Worst overall error | 0.007443699 | 0.0006834244 |
| Clock cycles per result | 10 | 14 |
| Angles tested | 361 | 361 |
| Failed cases | 0 | 0 |
| Meets 0.002 tolerance? | No | **Yes** |

**Key takeaways**

- At **12 iterations**, the worst error is about **0.00068**, roughly 3× inside the 0.002 limit.
- At **8 iterations**, the worst error is about **0.00744**, roughly 3.7× over the limit.
- **Trade-off:** 4 more iterations cost 4 more clock cycles and reduce the error by about **11×**.

![Accuracy and performance comparison](Simulation/results_comparison.png)

### Detailed Results

| Parameter | A. 8 Iterations | B. 12 Iterations |
|---|---|---|
| Total angles tested | 361 | 361 |
| Iterations | 8 | 12 |
| Maximum cosine error | 0.007443699 | 0.0006223892 |
| Angle of max cosine error | -106° | 58° |
| Maximum sine error | 0.007321629 | 0.0006834244 |
| Angle of max sine error | -16° | -148° |
| Worst overall error | 0.007443699 | 0.0006834244 |
| Worst error angle | -106° | -148° |
| Worst error output | Cosine | Sine |
| Clocks per result | 10 | 14 |
| Failed cases | 0 | 0 |

![Detailed results](Simulation/results_detailed.png)

### Simulation Waveforms (8 vs 12 Iterations)

The waveforms below show the start of the angular sweep (-180° onward). Each result takes **10 clocks** at 8 iterations and **14 clocks** at 12 iterations, visible in the spacing between `start` and `done` pulses. Note that the `max_*_error` signals in these screenshots are **running maxima over the visible angles only**; the full-sweep results are in the tables above.

**Cosine**

| 8 Iterations | 12 Iterations |
|---|---|
| ![8-iteration cosine](Simulation/waveform_8iter_cosine.png) | ![12-iteration cosine](Simulation/waveform_12iter_cosine.png) |

**Sine**

| 8 Iterations | 12 Iterations |
|---|---|
| ![8-iteration sine](Simulation/waveform_8iter_sine.png) | ![12-iteration sine](Simulation/waveform_12iter_sine.png) |

Each waveform shows `clk`, `rst`, `start`, `done`, the actual angle, reference and actual values, the error and running-maximum error, the Q14 fixed-point output (`cos_out` / `sin_out`) and the internal angle input (`angle_in`, in 1/256 degree units).

---

## Getting Started

### Prerequisites

- [Xilinx Vivado](https://www.xilinx.com/support/download.html) (any recent version; the free WebPACK/Standard edition is sufficient for simulation)

### Clone the Repository

```bash
git clone https://github.com/sujitswaroop-8/CORDIC-Sine-Cosine-Generator.git
cd CORDIC-Sine-Cosine-Generator
```

### Run the Simulation in Vivado (GUI)

1. Open Vivado and select **Create Project**.
2. Add `rtl/cordic.v` as a **design source**.
3. Add `testbench/tb_cordic_sincos.v` as a **simulation source**.
4. Set `tb_cordic_sincos` as the simulation top module.
5. Click **Run Simulation → Run Behavioral Simulation**.
6. Use the **Tcl Console** to view the self-checking testbench output, and the **Waveform window** to inspect signals.

### Run the Simulation (Command Line)

```bash
xvlog rtl/cordic.v testbench/tb_cordic_sincos.v
xelab tb_cordic_sincos -s cordic_sim
xsim cordic_sim -runall
```

To switch between the 8- and 12-iteration configurations, change the iteration setting in the design/testbench and re-run the simulation.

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
│   ├── results_comparison.png
│   ├── results_detailed.png
│   ├── waveform_8iter_cosine.png
│   ├── waveform_12iter_cosine.png
│   ├── waveform_8iter_sine.png
│   └── waveform_12iter_sine.png
│
├── README.md
└── .gitignore
```

---

## Tools Used

- Verilog HDL
- Xilinx Vivado (behavioral simulation with the Vivado Simulator)

---

## Future Improvements

- Pipelined CORDIC architecture for higher throughput
- Optimization of hardware resource utilization
- Extension to additional trigonometric functions
- FPGA implementation and hardware validation
- Further optimization of fixed-point precision and iteration count

---

## Author

**Natty Sujit Swaroop**
B.Tech – Electronics and Communication Engineering
Motilal Nehru National Institute of Technology Allahabad (MNNIT Allahabad)

GitHub: [@sujitswaroop-8](https://github.com/sujitswaroop-8)

**Domain:** Digital Design | RTL Design | Verilog HDL
