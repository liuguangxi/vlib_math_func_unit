# Fixed-Point Inverse Tangent (`mfu_atan`)

## Description

The `mfu_atan_w*` modules compute an unsigned fixed-point approximation of $\arctan(x)/\pi$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w)` format |
| `z` | $w$ bits | Output in `ufix(w,w+2)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The supported input range is $[0,1)$ and the corresponding output range is $[0,1/4)$, representing the angle in units of $\pi$.

For integer input code $A$, let $S=2^w$ and $x=A/S$. The ideal output code is $2^{w+2}\arctan(x)/\pi$. One output ULP is $2^{-(w+2)}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/2^{w+2}-\arctan(x)/\pi|}{2^{-(w+2)}}=|Z-2^{w+2}\arctan(A/S)/\pi|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For negative inputs, use the odd symmetry $\arctan(-x)=-\arctan(x)$. At the boundary $x=1$, the output is exactly $1/4$. For $x>1$, use $\arctan(x)=\pi/2-\arctan(1/x)$; the reciprocal argument is in the module's supported range. These transformations and output sign/offset handling are external to these modules.


## Algorithm and Implementation

Let $S=2^w$ and $f(A)=2^{w+2}\arctan(A/S)/\pi$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the inverse-tangent output code rounded to the nearest integer.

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

The $2L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. Since $\arctan(x)$ is concave for positive $x$, the midpoint lies above the endpoint chord and the non-negative coefficient $C$ models this curvature.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_atan_w4` | 16 | 0.46666085 ULP |
| `mfu_atan_w8` | 256 | 0.49225457 ULP |
| `mfu_atan_w12` | 4,096 | 0.49997182 ULP |
| `mfu_atan_w16` | 65,536 | 0.77134563 ULP |
| `mfu_atan_w20` | 1,048,576 | 0.76261474 ULP |
| `mfu_atan_w24` | 16,777,216 | 0.79024835 ULP |
