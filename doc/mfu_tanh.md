# Fixed-Point Hyperbolic Tangent (`mfu_tanh`)

## Description

The `mfu_tanh_w*` modules compute an unsigned fixed-point approximation of the hyperbolic tangent $\tanh(x)$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w-2)` format |
| `z` | $w$ bits (`w4`/`w8`: $w+1$ bits) | Output in `ufix(width,w)` format (`w4`: `ufix(5,4)`, `w8`: `ufix(9,8)`) |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The supported input range is $[0,4)$ and the corresponding output range is $[0,1)$.

For integer input code $A$, let $S=2^w$ and $x=A/2^{w-2}$. The ideal output code is $S\tanh(x)$. One output ULP is $2^{-w}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-\tanh(x)|}{2^{-w}}=|Z-S\tanh(A/2^{w-2})|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

The odd symmetry $\tanh(-x)=-\tanh(x)$ can extend the function to negative inputs. Apply the module to $|x|$ and negate the result externally when $x<0$.


## Algorithm and Implementation

The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(S\tanh(x))$, the output code rounded to the nearest integer.

The interpolated modules divide the input-code interval into $N$ equal segments of width $L=2^w/N$. For input code $A$, compute the segment index $q=\lfloor A/L\rfloor$, the remainder $r=A-qL$, and local position $t=r/L$. Segment endpoints are $A_0=qL$ and $A_1=A_0+L$. Define $f(A)=S\tanh(A/2^{w-2})$.

The `w16` module uses $N=512$ and linear interpolation with Q2 integer coefficients. The base coefficient includes a per-segment offset selected to reduce the maximum interpolation residual, and the slope coefficient approximates the endpoint difference:

$$
B\approx4f(A_0),\qquad D=\mathrm{round}(4(f(A_1)-f(A_0))).
$$

The output code is calculated with integer arithmetic and round-to-nearest:

$$
Z=\left\lfloor\frac{BL+Dr+2L}{4L}\right\rfloor.
$$

The `w20` and `w24` modules use $N=256$ and $N=1024$, respectively, and quadratic interpolation with Q2 integer coefficients:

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

The $2L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. Since $\tanh(x)$ is concave for positive $x$, the midpoint lies above the endpoint chord; the non-negative quadratic coefficient $C$ models this curvature.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_tanh_w4` | 16 | 0.48237206 ULP |
| `mfu_tanh_w8` | 256 | 0.49797959 ULP |
| `mfu_tanh_w12` | 4,096 | 0.49995385 ULP |
| `mfu_tanh_w16` | 65,536 | 0.83231946 ULP |
| `mfu_tanh_w20` | 1,048,576 | 0.76969295 ULP |
| `mfu_tanh_w24` | 16,777,216 | 0.80776454 ULP |
