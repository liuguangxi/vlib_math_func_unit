# Fixed-Point Cosine (`mfu_cos`)

## Description

The `mfu_cos_w*` modules compute a signed fixed-point approximation of $\cos(\pi x)$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w-1)` format |
| `z` | $(w+1)$ bits | Output in `sfix(w+1,w-1)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. Let $S=2^{w-1}$. The input represents $x=A/S$ over the range $[0,2)$, covering one full period of $\cos(\pi x)$. The output range is $[-1,1]$.

For integer input code $A$, the ideal output code is $S\cos(\pi A/S)$. One output ULP is $2^{-(w-1)}$. For input code $A$ and signed output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-\cos(\pi A/S)|}{2^{-(w-1)}}=|Z-S\cos(\pi A/S)|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For an angle $\theta$ in radians, convert to the input phase $x=\theta/\pi$ modulo 2, then encode $A=\mathrm{round}(Sx)$. The result is a signed fixed-point approximation of $\cos(\theta)$.


## Algorithm and Implementation

The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(S\cos(\pi A/S))$, the cosine output code rounded to the nearest integer.

The `w16`, `w20`, and `w24` modules reuse the corresponding sine implementation using the identity

$$
\cos(\pi x)=\sin\left(\pi\left(x+\frac{1}{2}\right)\right).
$$

In the fixed-point phase representation, this is a quarter-period offset: add $S/2=2^{w-2}$ to input code $A$ modulo $2S=2^w$, then apply the matching `mfu_sin_w*` module. The phase addition wraps around the full-period input range, and the sine module performs the symmetry folding, interpolation, and sign handling.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_cos_w4` | 16 | 0.39103626 ULP |
| `mfu_cos_w8` | 256 | 0.49033201 ULP |
| `mfu_cos_w12` | 4,096 | 0.49915488 ULP |
| `mfu_cos_w16` | 65,536 | 0.98321284 ULP |
| `mfu_cos_w20` | 1,048,576 | 0.75388746 ULP |
| `mfu_cos_w24` | 16,777,216 | 0.75792707 ULP |
