//==============================================================================
// mfu_acos_w16.v
//
// Combinational inverse cosine approximation for parameter w = 16.
//==============================================================================


module mfu_acos_w16 (
    input [15:0] a,     // input data, fixed-point format ufix(16,16)
    output [16:0] z     // output data, fixed-point format ufix(17,17)
);

// Local signals/variables
wire [15:0] z_asin;


// Instance of mfu_asin_w16
mfu_asin_w16 u_mfu_asin_w16 (
    .a  (a),
    .z  (z_asin)
);

// acos(a)/pi = 1/2 - asin(a)/pi
assign z = 17'd65536 - z_asin;

endmodule
