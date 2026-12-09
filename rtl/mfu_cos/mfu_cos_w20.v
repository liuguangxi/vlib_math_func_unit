//==============================================================================
// mfu_cos_w20.v
//
// Combinational cosine approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_cos_w20 (
    input [19:0] a,             // input data, fixed-point format ufix(20,19)
    output signed [20:0] z      // output data, fixed-point format sfix(21,19)
);

// Local signals/variables
wire [19:0] a_new;


// cos(pi*a) = sin(pi*(a+1/2))
assign a_new = {a[19] ^ a[18], ~a[18], a[17:0]};

// Instance of mfu_sin_w20
mfu_sin_w20 u_mfu_sin_w20 (
    .a  (a_new),
    .z  (z)
);

endmodule
