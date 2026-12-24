# Fixed-Point Inverse Hyperbolic Tangent (`mfu_atanh`)

## Description

The `mfu_atanh_w*` modules compute an unsigned fixed-point approximation of the inverse hyperbolic tangent, $\mathrm{arctanh}(x)$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `a` | $w$ bits | Input in `ufix(w,w)` format |
| `z` | $w$ bits | Output in `ufix(w,w-3)` format (`w4`: `ufix(4,3)`, `w8`: `ufix(8,6)`) |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, `w16`, or `w20`); the RTL modules have no parameters. The output formats are `ufix(4,3)` for `w4`, `ufix(8,6)` for `w8`, and `ufix(w,w-3)` for `w12`, `w16`, and `w20`. The supported input range is $[0,1)$. Since $\mathrm{arctanh}(x)$ tends to infinity as $x$ approaches 1, the maximum legal input is $1-2^{-w}$ and the corresponding output is finite.

For integer input code $A$, let $S=2^w$, $x=A/S$, and $T=2^{w-3}$. The ideal output code is $T\mathrm{arctanh}(x)$. One output ULP is $2^{-(w-3)}$. For input code $A$ and output code $Z$, the absolute error in ULPs is

$$
E(A)=\frac{|Z/T-\mathrm{arctanh}(x)|}{2^{-(w-3)}}=|Z-T\mathrm{arctanh}(A/S)|.
$$

The maximum absolute error is $E_{\max}=\max_A E(A)$ over all legal input codes.

For negative inputs, use the odd symmetry $\mathrm{arctanh}(-x)=-\mathrm{arctanh}(x)$. The sign handling is external to these unsigned modules. The function is only real-valued for $|x|<1$.


## Algorithm and Implementation

Let $T=2^{w-3}$ and $f(A)=T\mathrm{arctanh}(A/2^w)$. The `w4`, `w8`, and `w12` modules use the input code as a lookup-table address. Each entry stores $\mathrm{round}(f(A))$, the output code rounded to the nearest integer.

The `w16` and `w20` modules use quadratic interpolation over nonuniform segments. The segments become narrower as the input approaches $2^w$, where $\mathrm{arctanh}(x)$ changes rapidly. For a width $w$, the implementation uses $k_1=12$, $k_2=3$ for `w16`, and $k_1=15$, $k_2=4$ for `w20`. There are $2^{k_2}$ segments in each group. For groups $g=1,\ldots,k_1$, each segment has width $L=2^{w-g-k_2}$ and the group starts at $A_g=2^w-2^{w-g+1}$. The final group starts at $2^w-2^{w-k_1}$ and uses segments of width 2. Thus the segment boundaries are aligned to powers of two and concentrate resolution near the upper end of the input range.

For a selected segment, let $A_0$ be its start, $r=A-A_0$, and $t=r/L$. The coefficient generator fits a quadratic to $f(A_0+Lt)$ on the integer input points in that segment, choosing a minimax fit before quantizing its coefficients to Q2. Let the stored integer coefficients be $C_0,C_1,C_2$, each representing a coefficient divided by 4. The output code is evaluated with integer arithmetic and round-to-nearest:

$$
Z=\left\lfloor\frac{C_0L^2+C_1rL+C_2r^2+2L^2}{4L^2}\right\rfloor.
$$

The $2L^2$ term adds half of the divisor for round-to-nearest. The nonuniform segmentation and per-segment quadratic fit reduce the approximation error near the singularity at $x=1$.


## Simulation Results

The Python reference checks exhaustively check the legal input codes against a maximum absolute error limit of 1 ULP.

| Module | Legal input codes | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_atanh_w4` | 16 | 0.49934743 ULP |
| `mfu_atanh_w8` | 256 | 0.49998983 ULP |
| `mfu_atanh_w12` | 4,096 | 0.49999984 ULP |
| `mfu_atanh_w16` | 65,536 | 0.79597939 ULP |
| `mfu_atanh_w20` | 1,048,576 | 0.86101446 ULP |
