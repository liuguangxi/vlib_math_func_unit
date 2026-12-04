//==============================================================================
// mfu_log2_w4.v
//
// Combinational base-2 logarithm approximation corresponding to parameter w = 4.
//==============================================================================


module mfu_log2_w4 (
    input [4:0] a,      // input data, a[4] must be 1, fixed-point format ufix(5,4)
    output [3:0] z      // output data, fixed-point format ufix(4,4)
);

// Local signals/variables
reg [3:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a[3:0])
        4'd0: lut = 4'd0;
        4'd1: lut = 4'd1;
        4'd2: lut = 4'd3;
        4'd3: lut = 4'd4;
        4'd4: lut = 4'd5;
        4'd5: lut = 4'd6;
        4'd6: lut = 4'd7;
        4'd7: lut = 4'd8;
        4'd8: lut = 4'd9;
        4'd9: lut = 4'd10;
        4'd10: lut = 4'd11;
        4'd11: lut = 4'd12;
        4'd12: lut = 4'd13;
        4'd13: lut = 4'd14;
        4'd14: lut = 4'd15;
        4'd15: lut = 4'd15;
        default: lut = 4'd0;
    endcase
end

assign z = lut;

endmodule
