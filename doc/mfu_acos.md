# Fixed-Point Inverse Cosine (`mfu_acos`)

## Description

The `mfu_acos_w*` modules compute an unsigned fixed-point approximation of the inverse cosine, $\arccos(x)/\pi$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w)` format |
| `z` | $w+1$ bits | Output in `ufix(w+1,w+1)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, or `w20`); the RTL modules have no parameters. The supported input range is $[0,1)$, and the output represents the angle in units of $\pi$. On this range, the output is in $(0,1/2]$; at the included endpoint $x=0$, $\arccos(x)/\pi=1/2$.

For integer input code $A$, let $S=2^w$, $x=A/S$, and $T=2^{w+1}$. The ideal output code is $T\arccos(x)/\pi$. One output ULP is $2^{-(w+1)}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/T-\arccos(x)/\pi|}{2^{-(w+1)}}
    =|Z-T\arccos(A/S)/\pi|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For negative inputs, use $\arccos(-x)=\pi-\arccos(x)$. Apply the module to $|x|$ and complement the normalized result externally when $x<0$. The function is real-valued for $|x|\le 1$; the unsigned modules cover the non-negative interval below 1.


## Algorithm and Implementation

Let $T=2^{w+1}$ and $f(A)=T\arccos(A/2^w)/\pi$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the output code rounded to the nearest integer.

The `w16` and `w20` modules reuse `mfu_asin_w16` and `mfu_asin_w20`, respectively. They exploit

$$
\frac{\arccos(x)}{\pi}=\frac{1}{2}-\frac{\arcsin(x)}{\pi},
$$

so the output code is formed as

$$
Z=2^w-Z_{\mathrm{asin}},
$$

where $Z_{\mathrm{asin}}$ is the corresponding inverse-sine output code.

The `w4`, `w8`, and `w12` lookup tables and the complemented `w16`/`w20` inverse-sine results all use round-to-nearest output codes. The complement operation preserves the inverse-sine approximation error because the ideal inverse-cosine code is the same exact constant complement of the ideal inverse-sine code.


## Simulation Results

The Python reference checks exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_acos_w4` | 16 | 0.42622006 ULP |
| `mfu_acos_w8` | 256 | 0.49831084 ULP |
| `mfu_acos_w12` | 4,096 | 0.49971959 ULP |
| `mfu_acos_w16` | 65,536 | 0.94637507 ULP |
| `mfu_acos_w20` | 1,048,576 | 0.96291631 ULP |
