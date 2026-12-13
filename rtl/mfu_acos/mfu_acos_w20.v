//==============================================================================
// mfu_acos_w20.v
//
// Combinational inverse cosine approximation for parameter w = 20.
//==============================================================================


module mfu_acos_w20 (
    input [19:0] a,     // input data, fixed-point format ufix(20,20)
    output [20:0] z     // output data, fixed-point format ufix(21,21)
);

// Local signals/variables
wire [19:0] z_asin;


// Instance of mfu_asin_w20
mfu_asin_w20 u_mfu_asin_w20 (
    .a  (a),
    .z  (z_asin)
);

// acos(a)/pi = 1/2 - asin(a)/pi
assign z = 21'd1048576 - z_asin;

endmodule
