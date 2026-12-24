# Fixed-Point Four-Quadrant Inverse Tangent (`mfu_atan2`)

## Description

The `mfu_atan2_w*` modules compute an unsigned fixed-point approximation of the four-quadrant angle $\mathrm{atan2}(y,x)/\pi$. Each module is pure combinational.

| Signal | Width | Description |
| :---: | :---: | --- |
| `y` | $w$ bits | Signed input in `sfix(w,w-1)` format |
| `x` | $w$ bits | Signed input in `sfix(w,w-1)` format |
| `z` | $w$ bits | Unsigned output in `ufix(w,w-1)` format |

Here, $w$ is part of the module name (`w4`, `w8`, `w12`, or `w16`); the RTL modules have no parameters. The inputs represent values in $[-1,1)$, with integer codes from $-2^{w-1}$ through $2^{w-1}-1$. The output encodes the angle in units of $\pi$, wrapped into $[0,2)$. Thus an angle in $[-\pi,\pi)$ is represented by adding 2 to a negative normalized angle. The pair $(x,y)=(0,0)$ is assigned output zero, although its mathematical angle is undefined.

For integer input codes $X$ and $Y$, let $S=2^{w-1}$ and $x=X/S$, $y=Y/S$. The ideal output code before wrapping is

$$
Z_{\mathrm{ideal}}=S\frac{\mathrm{atan2}(y,x)}{\pi}.
$$

One output ULP is $1/S=2^{-(w-1)}$, and one full turn spans $2^w$ output codes. For output code $Z$, define the wrapped absolute error in ULPs as

$$
E(X,Y)=\min_{k\in\mathbb{Z}}|Z-Z_{\mathrm{ideal}}+k2^w|.
$$

The maximum absolute error is the maximum of $E(X,Y)$ over the input pairs checked for each module.


## Algorithm and Implementation

The `w4` module uses the concatenated input pair as a lookup-table address. Each entry stores the wrapped angle code rounded to the nearest integer.

The `w8`, `w12`, and `w16` modules use fixed-point CORDIC vectoring. The following equations describe its angle and vector updates. Let $X,Y$ be the signed input codes. First rotate an input with negative $x$ by $\pi$ and reflect it into the right half-plane:

$$
(X_a,Y_a)=\begin{cases}
(-X,-Y), &X<0\\
(X,Y), &X\ge 0
\end{cases}
$$

$$
\Theta_0=\begin{cases}
Q/2, &X<0\\
0, &X\ge0
\end{cases}
$$

The RTL selects a common left shift $n$ from the leading nonzero bits of $X_a$ and $Y_a$ to use the available vector precision. Conceptually, $x_0=2^nX_a$ and $y_0=2^nY_a$; low-order bits are discarded as needed to fit the finite-width vector registers. The origin is handled separately. For the CORDIC iterations, define $d_i=+1$ when $y_i\ge0$ and $d_i=-1$ otherwise. The quantized angle step is

$$
K_i=\mathrm{round}\left(Q\frac{\arctan(2^{-i})}{\pi}\right).
$$

For each iteration, the RTL uses arithmetic right shifts (which retain only integer bit positions) and signed fixed-width vector registers:

$$
y_{i+1}=\begin{cases}
y_i-d_i(x_i\mathbin{\texttt{>>>}}i),&0\le i\le w-2\\
y_i,&i>w-2
\end{cases}
$$

$$
x_{i+1}=\begin{cases}
x_i+d_i(y_i\mathbin{\texttt{>>>}}i),&0\le i\le w/2-2\\
x_i,&i>w/2-2
\end{cases}
$$

and accumulates the angle as $\Theta_{i+1}=\Theta_i+d_iK_i$. The RTL angle-step codes and internal scales are:

| Module | $Q$ | $K_i$ in iteration order |
| --- | ---: | --- |
| `mfu_atan2_w8` | $2^{11}$ | 512, 302, 160, 81, 41, 20, 10, 5 |
| `mfu_atan2_w12` | $2^{15}$ | 8192, 4836, 2555, 1297, 651, 326, 163, 81, 41, 20, 10, 5 |
| `mfu_atan2_w16` | $2^{20}$ | 262144, 154753, 81767, 41506, 20834, 10427, 5215, 2608, 1304, 652, 326, 163, 81, 41, 20, 10 |

These are quantized approximations to $Q\arctan(2^{-i})/\pi$. The RTL realizes the signed update by subtracting $\sum_iK_i$ from the initial angle and adding $2K_i$ for iterations with $y_i\ge0$, which is equivalent to adding $d_iK_i$. With $h=4$ for `w8/w12` and $h=5$ for `w16`, the rounded output is

$$
Z=\left((\Theta_N+2^{h-1})\mathbin{\texttt{>>>}}h\right)\bmod 2^w,
$$

$$
Q=2^{w-1+h}.
$$

The special case $(X,Y)=(0,0)$ overrides this result with $Z=0$. The modulo operation wraps the signed angle code into the unsigned $w$-bit range $[0,2^w)$.


## Simulation Results

The Python reference test exhaustively checks all input pairs for `w4`, `w8`, and `w12`. For `w16`, it checks selected boundary and focused input pairs plus 1,000,000 pseudo-random input pairs. All checked cases are compared using wrapped angle error and a maximum absolute error limit of 1 ULP.

| Module | Input pairs checked | Maximum absolute error |
| --- | ---: | ---: |
| `mfu_atan2_w4` | 256 (exhaustive) | 0.49733633 ULP |
| `mfu_atan2_w8` | 65,536 (exhaustive) | 0.91866726 ULP |
| `mfu_atan2_w12` | 16,777,216 (exhaustive) | 0.97839418 ULP |
| `mfu_atan2_w16` | 1,150,544 (focused and random) | 0.99743358 ULP |
