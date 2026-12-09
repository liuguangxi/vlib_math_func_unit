//==============================================================================
// mfu_cos_w16.v
//
// Combinational cosine approximation corresponding to parameter w = 16.
//==============================================================================


module mfu_cos_w16 (
    input [15:0] a,             // input data, fixed-point format ufix(16,15)
    output signed [16:0] z      // output data, fixed-point format sfix(17,15)
);

// Local signals/variables
wire [15:0] a_new;


// cos(pi*a) = sin(pi*(a+1/2))
assign a_new = {a[15] ^ a[14], ~a[14], a[13:0]};

// Instance of mfu_sin_w16
mfu_sin_w16 u_mfu_sin_w16 (
    .a  (a_new),
    .z  (z)
);

endmodule
