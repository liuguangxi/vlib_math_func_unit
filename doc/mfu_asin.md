# Fixed-Point Inverse Sine (`mfu_asin`)

## Description

The `mfu_asin_w*` modules compute an unsigned fixed-point approximation of the inverse sine, $\arcsin(x)/\pi$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w)` format |
| `z` | $w$ bits | Output in `ufix(w,w+1)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, or `w20`); the RTL modules have no parameters. The supported input range is $[0,1)$, and the output represents the angle in units of $\pi$. The value at the excluded boundary $x=1$ would be $1/2$.

For integer input code $A$, let $S=2^w$, $x=A/S$, and $T=2^{w+1}$. The ideal output code is $T\mathrm{arcsin}(x)/\pi$. One output ULP is $2^{-(w+1)}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/T-\arcsin(x)/\pi|}{2^{-(w+1)}}
    =|Z-T\arcsin(A/S)/\pi|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For negative inputs, use the odd symmetry $\arcsin(-x)=-\arcsin(x)$. Apply the module to $|x|$ and negate the result externally when $x<0$. The function is real-valued for $|x|\le 1$; the unsigned modules cover the interval below 1.


## Algorithm and Implementation

Let $T=2^{w+1}$ and $f(A)=T\arcsin(A/2^w)/\pi$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the output code rounded to the nearest integer.

The `w16` and `w20` modules use quadratic interpolation over nonuniform segments. The segments become narrower as the input approaches $2^w$, where the slope of $\arcsin(x)$ increases. For `w16`, there are 12 groups with 8 segments per group, followed by a final group of 8 segments of width 2. For `w20`, there are 15 groups with 16 segments per group, followed by a final group of 16 segments of width 2. In general, with group parameters $(k_1,k_2)$, the first $k_1$ groups have $2^{k_2}$ segments of width $2^{w-g-k_2}$, starting at

$$
A_g=2^w-2^{w-g+1},\qquad g=1,\ldots,k_1,
$$

and the final group starts at $2^w-2^{w-k_1}$ with segment width 2. The parameters are $(k_1,k_2)=(12,3)$ for `w16` and $(15,4)$ for `w20`.

For a selected segment, let $A_0$ be its start, $L$ its width, and $r=A-A_0$. All coefficients are stored in Q2 integer format and the result is rounded to the nearest output code.

The `w16` coefficients are derived from the two endpoints and midpoint:

$$
\begin{array}{l}
B=\mathrm{round}(4f(A_0)),\\
D=\mathrm{round}(4(f(A_0+L)-f(A_0))),\\
C=\mathrm{round}\left(4\left(f(A_0+L/2)-\frac{f(A_0)+f(A_0+L)}{2}\right)\right).
\end{array}
$$

The output code is

$$
Z=\left\lfloor\frac{BL^2+DrL+4Cr(L-r)+2L^2}{4L^2}\right\rfloor.
$$

The `w20` module stores Q2 coefficients $C_0,C_1,C_2$ from a per-segment minimax quadratic fit to $f(A_0+Lt)$, where $t=r/L$. Its output code is

$$
Z=\left\lfloor\frac{C_0L^2+C_1rL+C_2r^2+2L^2}{4L^2}\right\rfloor.
$$

In both equations, the $2L^2$ term adds half of the integer divisor for round-to-nearest. The nonuniform segmentation allocates more interpolation resolution to the high-curvature region near $x=1$.


## Simulation Results

The Python reference checks exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_asin_w4` | 16 | 0.42622006 ULP |
| `mfu_asin_w8` | 256 | 0.49831084 ULP |
| `mfu_asin_w12` | 4,096 | 0.49971959 ULP |
| `mfu_asin_w16` | 65,536 | 0.94637507 ULP |
| `mfu_asin_w20` | 1,048,576 | 0.96291631 ULP |
