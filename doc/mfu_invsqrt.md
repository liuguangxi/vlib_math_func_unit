# Fixed-Point Reciprocal Square Root (`mfu_invsqrt`)

## Description

The `mfu_invsqrt_w*` modules compute an unsigned fixed-point approximation of $1/\sqrt{x}$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w)` format (the two most significant bits must not both be 0) |
| `z` | $(w+2)$ bits | Output in `ufix(w+2,w)` format |

Here, `w` is the number of fractional bits. It is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The supported input range is $[1/4, 1)$ and the corresponding output range is $(1, 2]$.

For integer input code $A$, let $S=2^w$ and $x=A/S$. The ideal output code is $S/\sqrt{x}=S\sqrt{S/A}$. One output ULP is $2^{-w}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-1/\sqrt{x}|}{2^{-w}}=|Z-S\sqrt{S/A}|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For a positive input outside this range, write $x=m\times 2^e$, where $1/4\le m<1$ and $e$ is even. Apply the module to the fixed-point encoding of $m$, then scale its result by $2^{-e/2}$: $1/\sqrt{x}=(1/\sqrt{m})\times 2^{-e/2}$. Since $e/2$ is an integer, this scaling is a shift operation external to these modules.


## Algorithm and Implementation

Let $S=2^w$ and $f(A)=S\sqrt{S/A}$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the reciprocal square-root output code rounded to the nearest integer.

For the interpolated modules, divide the input-code interval into $N$ equal segments of width $L=S/N$. For input code $A$, compute the segment index $q=\lfloor A/L\rfloor$, the remainder $r=A-qL$, and local position $t=r/L$. Segment endpoints are $A_0=qL$ and $A_1=A_0+L$. Only segments in the supported input range are stored.

The `w16` module uses $N=1024$ and linear interpolation. Its table stores Q1 integer coefficients $B=\mathrm{round}(2f(A_0))$ and $D=\mathrm{round}(2(f(A_0)-f(A_1)))$. The output code is calculated with integer arithmetic and round-to-nearest:

$$
Z=\left\lfloor\frac{BL-Dr+L}{2L}\right\rfloor.
$$

The `w20` and `w24` modules use $N=256$ and $N=512$, respectively, and quadratic interpolation. They store Q1 and Q2 coefficients, respectively. For coefficient scale $Q$, where $Q=2$ for `w20` and $Q=4$ for `w24`, each segment stores

$$
\begin{array}{l}
B=\mathrm{round}(Qf(A_0)),\\
D=\mathrm{round}(Q(f(A_0)-f(A_1))),\\
C=\mathrm{round}\left(Q\left(\frac{f(A_0)+f(A_1)}{2}-f(A_0+L/2)\right)\right).
\end{array}
$$

The corresponding output code is

$$
Z=\left\lfloor\frac{BL^2-DrL-4Cr(L-r)+QL^2/2}{QL^2}\right\rfloor.
$$

The $L$ and $QL^2/2$ terms add half of the respective integer divisor for round-to-nearest. The negative quadratic correction models the curvature between the segment endpoints.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_invsqrt_w4` | 12 | 0.47527106 ULP |
| `mfu_invsqrt_w8` | 192 | 0.49853037 ULP |
| `mfu_invsqrt_w12` | 3,072 | 0.49990843 ULP |
| `mfu_invsqrt_w16` | 49,152 | 0.95000992 ULP |
| `mfu_invsqrt_w20` | 786,432 | 0.98900955 ULP |
| `mfu_invsqrt_w24` | 12,582,912 | 0.84924929 ULP |
