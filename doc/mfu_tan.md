# Fixed-Point Tangent (`mfu_tan`)

## Description

The `mfu_tan_w*` modules compute an unsigned fixed-point approximation of $\tan(\pi x)$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w+2)` format |
| `z` | $w$ bits | Output in `ufix(w,w)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The supported input range is $[0,1/4)$, corresponding to $0\le\pi x<\pi/4$. The output range is $[0,1)$.

For integer input code $A$, let $S=2^w$ and $x=A/(4S)$. The ideal output code is $S\tan(\pi x)$. One output ULP is $2^{-w}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-\tan(\pi x)|}{2^{-w}}=|Z-S\tan(\pi A/(4S))|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

At the boundary $x=1/4$, $\tan(\pi x)=1$. For inputs in $(1/4,1/2)$, use $\tan(\pi x)=1/\tan(\pi(1/2-x))$; the argument $1/2-x$ is in $(0,1/4)$ and can be evaluated by this module, with the reciprocal taken externally.


## Algorithm and Implementation

Let $f(A)=S\tan(\pi A/(4S))$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the tangent output code rounded to the nearest integer.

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
C=\mathrm{round}\left(4\left(\frac{f(A_0)+f(A_1)}{2}-f(A_0+L/2)\right)\right).
\end{array}
$$

The corresponding output code is

$$
Z=\left\lfloor\frac{BL^2+DrL-4Cr(L-r)+2L^2}{4L^2}\right\rfloor.
$$

The $2L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. Since $\tan(\pi x)$ is convex over the supported interval, the midpoint lies below the endpoint chord; the non-negative coefficient $C$ models this curvature.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_tan_w4` | 16 | 0.49844530 ULP |
| `mfu_tan_w8` | 256 | 0.49863251 ULP |
| `mfu_tan_w12` | 4,096 | 0.49992054 ULP |
| `mfu_tan_w16` | 65,536 | 0.90418031 ULP |
| `mfu_tan_w20` | 1,048,576 | 0.90662124 ULP |
| `mfu_tan_w24` | 16,777,216 | 0.76690231 ULP |
