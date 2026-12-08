//==============================================================================
// mfu_invsqrt_w4.v
//
// Combinational reciprocal square root approximation corresponding to parameter w = 4.
//==============================================================================


module mfu_invsqrt_w4 (
    input [3:0] a,      // input data, a[3:2] must not be 2'b00, fixed-point format ufix(4,4)
    output [5:0] z      // output data, fixed-point format ufix(6,4)
);

// Local signals/variables
reg [5:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a)
        4'd4: lut = 6'd32;
        4'd5: lut = 6'd29;
        4'd6: lut = 6'd26;
        4'd7: lut = 6'd24;
        4'd8: lut = 6'd23;
        4'd9: lut = 6'd21;
        4'd10: lut = 6'd20;
        4'd11: lut = 6'd19;
        4'd12: lut = 6'd18;
        4'd13: lut = 6'd18;
        4'd14: lut = 6'd17;
        4'd15: lut = 6'd17;
        default: lut = 6'd32;
    endcase
end

assign z = lut;

endmodule
