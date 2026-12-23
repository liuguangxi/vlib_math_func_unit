# Fixed-Point Sigmoid (`mfu_sigmoid`)

## Description

The `mfu_sigmoid_w*` modules compute an unsigned fixed-point approximation of the sigmoid function $\sigma(x)=1/(1+\mathrm{e}^{-x})$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w-3)` format |
| `z` | $w$ bits (`w4`/`w8`: $w+1$ bits) | Output in `ufix(width,w)` format (`w4`: `ufix(5,4)`, `w8`: `ufix(9,8)`) |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, `w20`, or `w24`); the RTL modules have no parameters. The input range is $[0,8)$ and the corresponding sigmoid output range is $[1/2,1)$.

For integer input code $A$, let $S=2^w$ and $x=A/2^{w-3}$. The ideal output code is $S\sigma(x)$. One output ULP is $2^{-w}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/S-\sigma(x)|}{2^{-w}}=|Z-S/(1+\mathrm{e}^{-A/2^{w-3}})|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

The sigmoid identity $\sigma(-x)=1-\sigma(x)$ can be used to extend the function to negative inputs. The input sign handling and output complement are external to these modules.


## Algorithm and Implementation

The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(S\sigma(x))$, the sigmoid output code rounded to the nearest integer.

The `w16`, `w20`, and `w24` modules divide the input-code interval into equal-width segments. For segment index $q$ and input code $A$, let $r$ be the offset from the segment start, and let $L$ be the segment width. The segment endpoints correspond to input values $x_0$ and $x_1$, with output-code function $f(x)=S\sigma(x)$.

The `w16` module uses 256 segments and a Q3 linear approximation. The base coefficient includes a small per-segment offset chosen to minimize the worst residual across the segment; the slope coefficient is the rounded endpoint difference:

$$
B\approx 8f(x_0),\qquad D=\mathrm{round}(8(f(x_1)-f(x_0))).
$$

The output code is calculated with integer arithmetic and round-to-nearest:

$$
Z=\left\lfloor\frac{BL+Dr+4L}{8L}\right\rfloor.
$$

The `w20` and `w24` modules use 256 and 512 segments, respectively, and quadratic interpolation with Q2 integer coefficients:

$$
\begin{array}{l}
B=\mathrm{round}(4f(x_0)),\\
D=\mathrm{round}(4(f(x_1)-f(x_0))),\\
C=\mathrm{round}\left(4\left(f((x_0+x_1)/2)-\frac{f(x_0)+f(x_1)}{2}\right)\right).
\end{array}
$$

The corresponding output code is

$$
Z=\left\lfloor\frac{BL^2+DrL+4Cr(L-r)+2L^2}{4L^2}\right\rfloor.
$$

The $4L$ and $2L^2$ terms add half of the respective integer divisor for round-to-nearest. Over the supported positive input range, the sigmoid curve is concave, so its midpoint lies above the endpoint chord; the non-negative quadratic coefficient $C$ models this curvature.


## Simulation Results

The Python reference checks and RTL testbenches exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_sigmoid_w4` | 16 | 0.46899569 ULP |
| `mfu_sigmoid_w8` | 256 | 0.49697912 ULP |
| `mfu_sigmoid_w12` | 4,096 | 0.49982811 ULP |
| `mfu_sigmoid_w16` | 65,536 | 0.94287795 ULP |
| `mfu_sigmoid_w20` | 1,048,576 | 0.78105373 ULP |
| `mfu_sigmoid_w24` | 16,777,216 | 0.78089465 ULP |
