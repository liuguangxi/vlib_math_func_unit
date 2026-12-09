//==============================================================================
// mfu_cos_w4.v
//
// Combinational cosine approximation corresponding to parameter w = 4.
//==============================================================================


module mfu_cos_w4 (
    input [3:0] a,              // input data, fixed-point format ufix(4,3)
    output signed [4:0] z       // output data, fixed-point format sfix(5,3)
);

// Local signals/variables
reg signed [4:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a)
        4'd0: lut = 5'sd8;
        4'd1: lut = 5'sd7;
        4'd2: lut = 5'sd6;
        4'd3: lut = 5'sd3;
        4'd4: lut = 5'sd0;
        4'd5: lut = -5'sd3;
        4'd6: lut = -5'sd6;
        4'd7: lut = -5'sd7;
        4'd8: lut = -5'sd8;
        4'd9: lut = -5'sd7;
        4'd10: lut = -5'sd6;
        4'd11: lut = -5'sd3;
        4'd12: lut = 5'sd0;
        4'd13: lut = 5'sd3;
        4'd14: lut = 5'sd6;
        4'd15: lut = 5'sd7;
        default: lut = 5'sd0;
    endcase
end

assign z = lut;

endmodule
