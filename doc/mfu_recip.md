# Fixed-Point Reciprocal (`mfu_recip`)

## Description

The `mfu_recip_w*` modules compute an unsigned fixed-point approximation of $1/x$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $(w+1)$ bits | Input in `ufix(w+1,w)` format (the most significant bit must be 1) |
| `z` | $(w+1)$ bits | Output in `ufix(w+1,w)` format |

Here, `w` is the number of fractional bits. It is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The supported input range is $[1, 2)$ and the corresponding output range is $(1/2, 1]$.

For integer input code $A$, $x=A/2^w$, and the ideal output code is $2^w/x=2^{2w}/A$. One output ULP is the value of the least significant output bit, $2^{-w}$. For input code $A$ and output code $Z$, the absolute error in ULPs is
$$
E(A)=\frac{|Z/2^w-1/x|}{2^{-w}}=|Z-2^{2w}/A|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

To use the unit for a positive value outside this range, write $x=m\times 2^e$, where $1\le m<2$. Apply the module to the fixed-point encoding of $m$, then scale its result by $2^{-e}$: $1/x=(1/m)\times 2^{-e}$. The exponent scaling is external to these modules.


## Algorithm and Implementation

Let $S=2^w$ and $f(A)=S^2/A$. The `w4`, `w8`, and `w12` modules use the low $w$ input bits as a lookup-table address. Each entry stores $\operatorname{round}(f(A))$, the reciprocal output code rounded to the nearest integer.

For the interpolated modules, divide the input-code interval into $N$ equal segments of width $L=S/N$. For input code $A$, compute the segment index $s=\lfloor(A-S)/L\rfloor$, the remainder $r=(A-S)-sL$, and local position $t=r/L$. Segment endpoints are $A_0=S+sL$ and $A_1=A_0+L$.

The `w16` module uses $N=256$ and linear interpolation. Its table stores Q2 integer coefficients $B=\operatorname{round}(4f(A_0))$ and $D=\operatorname{round}(4(f(A_0)-f(A_1)))$. The output code is calculated with integer arithmetic and round-to-nearest:
$$
Z=\left\lfloor\frac{BL-Dr+2L}{4L}\right\rfloor.
$$

The `w20` and `w24` modules use $N=64$ and $N=256$, respectively, and quadratic interpolation. Each segment stores Q2 integer coefficients
$$
\begin{array}{l}
B=\operatorname{round}(4f(A_0)),\\
D=\operatorname{round}(4(f(A_0)-f(A_1))),\\
C=\operatorname{round}\left(4\left(\frac{f(A_0)+f(A_1)}{2}-f(A_0+L/2)\right)\right).
\end{array}
$$

The corresponding output code is
$$
Z=\left\lfloor\frac{BL^2-DrL-4Cr(L-r)+2L^2}{4L^2}\right\rfloor.
$$

The $2L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. The quadratic correction models the curvature between the segment endpoints.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_recip_w4` | 16 | 0.48148148 ULP |
| `mfu_recip_w8` | 256 | 0.49803922 ULP |
| `mfu_recip_w12` | 4,096 | 0.49987790 ULP |
| `mfu_recip_w16` | 65,536 | 0.81044487 ULP |
| `mfu_recip_w20` | 1,048,576 | 0.78132002 ULP |
| `mfu_recip_w24` | 16,777,216 | 0.82402004 ULP |
