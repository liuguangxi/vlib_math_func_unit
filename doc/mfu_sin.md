# Fixed-Point Sine (`mfu_sin`)

## Description

The `mfu_sin_w*` modules compute a signed fixed-point approximation of $\sin(\pi x)$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w-1)` format |
| `z` | $(w+1)$ bits | Output in `sfix(w+1,w-1)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. Let $S=2^{w-1}$. The input represents $x=A/S$ over the range $[0,2)$, covering one full period of $\sin(\pi x)$. The output range is $[-1,1]$.

For integer input code $A$, the ideal output code is $S\sin(\pi A/S)$. One output ULP is $2^{-(w-1)}$. For input code $A$ and signed output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-\sin(\pi A/S)|}{2^{-(w-1)}}=|Z-S\sin(\pi A/S)|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For an angle $\theta$ in radians, convert to the input phase $x=\theta/\pi$ modulo 2, then encode $A=\mathrm{round}(Sx)$. The result is a signed fixed-point approximation of $\sin(\theta)$.


## Algorithm and Implementation

The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(S\sin(\pi A/S))$, the sine output code rounded to the nearest integer.

The `w16`, `w20`, and `w24` modules use quarter-wave symmetry to reduce the lookup table and interpolation logic. The most significant input bit selects the output sign. The remaining phase is folded onto the non-negative quarter-wave interval: if $P=A\bmod S$, then $R=P$ for $P\le S/2$ and $R=S-P$ otherwise. The magnitude is interpolated for $R$, then negated when the sign bit is set. The quarter-wave peak at $R=S/2$ is handled directly.

Divide the folded interval into $N$ equal segments of width $L=S/(2N)$. For folded input code $R$, compute the segment index $q=\lfloor R/L\rfloor$, the remainder $r=R-qL$, and local position $t=r/L$. Segment endpoints are $A_0=qL$ and $A_1=A_0+L$. Define $f(A)=S\sin(\pi A/S)$ over this quarter-wave interval.

The `w16` module uses $N=256$ and linear interpolation. Its table stores Q1 integer coefficients

$$
B=\mathrm{round}(2f(A_0)),\qquad
D=\mathrm{round}(2(f(A_1)-f(A_0))).
$$

The output magnitude is calculated with integer arithmetic and round-to-nearest:

$$
M=\left\lfloor\frac{BL+Dr+L}{2L}\right\rfloor.
$$

The `w20` and `w24` modules use $N=64$ and $N=256$, respectively, and quadratic interpolation. They store Q2 integer coefficients

$$
\begin{array}{l}
B=\mathrm{round}(4f(A_0)),\\
D=\mathrm{round}(4(f(A_1)-f(A_0))),\\
C=\mathrm{round}\left(4\left(f(A_0+L/2)-\frac{f(A_0)+f(A_1)}{2}\right)\right).
\end{array}
$$

The corresponding output magnitude is

$$
M=\left\lfloor\frac{BL^2+DrL+4Cr(L-r)+2L^2}{4L^2}\right\rfloor.
$$

The $L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. Since the sine curve is concave over the first quarter-wave, the midpoint lies above the endpoint chord and the quadratic coefficient $C$ models this curvature. The final output is $M$ or $-M$ according to the selected sign.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_sin_w4` | 16 | 0.39103626 ULP |
| `mfu_sin_w8` | 256 | 0.49033201 ULP |
| `mfu_sin_w12` | 4,096 | 0.49915488 ULP |
| `mfu_sin_w16` | 65,536 | 0.98321284 ULP |
| `mfu_sin_w20` | 1,048,576 | 0.75388746 ULP |
| `mfu_sin_w24` | 16,777,216 | 0.75792707 ULP |
