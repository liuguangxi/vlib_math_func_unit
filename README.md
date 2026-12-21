# Verilog Library of Mathematical Function Units

## Introduction

This project provides combinational Verilog RTL for fixed-point mathematical functions. It includes trigonometric, inverse trigonometric, hyperbolic, logarithmic, exponential, reciprocal, square-root, and sigmoid units. Each function is available in several input widths to balance precision and hardware cost.

## Directory

```text
vlib_math_func_unit
├── doc/    Project documentation resources
├── model/  Python reference models and numerical error checks
├── rtl/    Verilog implementations, grouped by function and width
├── tb/     SystemVerilog testbenches for the RTL modules
├── sim/    ModelSim/Questa simulation scripts and file lists
```

## Design

Each RTL module is named `mfu_<function>_w<width>`, for example `mfu_sin_w16`. Available widths are selected per function from `w4`, `w8`, `w12`, `w16`, `w20`, and `w24`. Fixed-point input and output formats are documented in each source file. Modules are combinational and have no clock or reset interface.

The implementations use the method that best fits each function and width, including lookup tables, piecewise interpolation, integer arithmetic, and CORDIC-style rotation for `atan2`. The modules are organized as independent units so that a design can select only the required functions and precisions.

| Function | Function Description | Mathematical Expression |
| :------: | ------ | :------: |
| `recip` | reciprocal | $\displaystyle\frac{1}{a}$ |
| `sqrt` | square root | $\sqrt{a}$ |
| `invsqrt` | reciprocal square root | $\displaystyle\frac{1}{\sqrt{a}}$ |
| `sin` | sine | $\sin(\pi a)$ |
| `cos` | cosine | $\cos(\pi a)$ |
| `tan` | tangent | $\tan(\pi a)$ |
| `tanh` | hyperbolic tangent | $\tanh(a)$ |
| `asin` | inverse sine | $\displaystyle\frac{\arcsin(a)}{\pi}$ |
| `acos` | inverse cosine | $\displaystyle\frac{\arccos(a)}{\pi}$ |
| `atan` | inverse tangent | $\displaystyle\frac{\arctan(a)}{\pi}$ |
| `atan2` | four quadrant inverse tangent | $\displaystyle\frac{\mathrm{arctan2}(y, x)}{\pi}$ |
| `atanh` | inverse hyperbolic tangent | $\mathrm{arctanh}(a)$ |
| `log2` | base-2 logarithm | $\log_2(a)$ |
| `pow2` | base-2 exponential | $2^a$ |
| `sigmoid` | sigmoid function | $\displaystyle\frac{1}{1+\mathrm{e}^{-a}}$ |

## Model

The `model/` directory contains Python fixed-point reference implementations with the same function and width naming scheme as the RTL. These models define the expected numerical behavior and fixed-point scaling used by the testbenches.

## Verification

Python test scripts compare each reference model with the corresponding mathematical function and report the maximum absolute error in ULPs. The checks use a one-ULP error limit.

RTL testbenches in `tb/` perform the same error checks against the Verilog outputs. From a function directory under `sim/`, run `run_all.bat` with ModelSim to compile and simulate all available widths. Each width has a file list and a Tcl run script.
