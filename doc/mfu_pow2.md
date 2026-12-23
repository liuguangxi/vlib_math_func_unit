# Fixed-Point Base-2 Exponential (`mfu_pow2`)

## Description

The `mfu_pow2_w*` modules compute an unsigned fixed-point approximation of $2^x$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w)` format |
| `z` | $(w+1)$ bits | Output in `ufix(w+1,w)` format |

Here, $w$ is the number of fractional bits. It is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The supported input range is $[0, 1)$ and the corresponding output range is $[1, 2)$.

For integer input code $A$, let $S=2^w$ and $x=A/S$. The ideal output code is $S2^x$. One output ULP is $2^{-w}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-2^x|}{2^{-w}}=|Z-S2^{A/S}|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For an exponent outside this range, write $x=n+f$, where $n$ is an integer and $0\le f<1$. Apply the module to the fixed-point encoding of $f$, then scale its result by $2^n$: $2^x=2^f\times 2^n$. The exponent scaling is external to these modules.

To compute the exponential function, use the change of base relation $\mathrm{e}^x=2^{x\log_2\mathrm{e}}$.


## Algorithm and Implementation

Let $S=2^w$ and $f(A)=S2^{A/S}$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the power-of-two output code rounded to the nearest integer.

For the interpolated modules, divide the input-code interval into $N$ equal segments of width $L=S/N$. For input code $A$, compute the segment index $q=\lfloor A/L\rfloor$, the remainder $r=A-qL$, and local position $t=r/L$. Segment endpoints are $A_0=qL$ and $A_1=A_0+L$.

The `w16` module uses $N=256$ and linear interpolation. Its table stores Q2 integer coefficients

$$
B=\mathrm{round}(4f(A_0)),\qquad
D=\mathrm{round}(4(f(A_1)-f(A_0))).
$$

The output code is calculated with integer arithmetic and round-to-nearest:

$$
Z=\left\lfloor\frac{BL+Dr+2L}{4L}\right\rfloor.
$$

The `w20` and `w24` modules use $N=64$ and $N=256$, respectively, and quadratic interpolation. Each segment stores Q2 integer coefficients

$$
\begin{array}{l}
B=\mathrm{round}(4f(A_0)),\\
D=\mathrm{round}(4(f(A_1)-f(A_0))),\\
C=\mathrm{round}\left(4\left(f(A_0+L/2)-\frac{f(A_0)+f(A_1)}{2}\right)\right).
\end{array}
$$

The corresponding output code is

$$
Z=\left\lfloor\frac{BL^2+DrL+4Cr(L-r)+2L^2}{4L^2}\right\rfloor.
$$

The $2L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. Because $2^x$ is convex, the midpoint lies below the endpoint chord, so the quadratic coefficient $C$ is non-positive and supplies the curvature correction between the segment endpoints.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_pow2_w4` | 16 | 0.44812372 ULP |
| `mfu_pow2_w8` | 256 | 0.49709284 ULP |
| `mfu_pow2_w12` | 4,096 | 0.49999910 ULP |
| `mfu_pow2_w16` | 65,536 | 0.72443842 ULP |
| `mfu_pow2_w20` | 1,048,576 | 0.74974502 ULP |
| `mfu_pow2_w24` | 16,777,216 | 0.78447709 ULP |
