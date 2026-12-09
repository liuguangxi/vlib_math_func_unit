//==============================================================================
// mfu_cos_w24.v
//
// Combinational cosine approximation corresponding to parameter w = 24.
//==============================================================================


module mfu_cos_w24 (
    input [23:0] a,             // input data, fixed-point format ufix(24,23)
    output signed [24:0] z      // output data, fixed-point format sfix(25,23)
);

// Local signals/variables
wire [23:0] a_new;


// cos(pi*a) = sin(pi*(a+1/2))
assign a_new = {a[23] ^ a[22], ~a[22], a[21:0]};

// Instance of mfu_sin_w24
mfu_sin_w24 u_mfu_sin_w24 (
    .a  (a_new),
    .z  (z)
);

endmodule
