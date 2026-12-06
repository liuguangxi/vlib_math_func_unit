//==============================================================================
// mfu_pow2_w4.v
//
// Combinational base-2 exponential approximation corresponding to parameter w = 4.
//==============================================================================


module mfu_pow2_w4 (
    input [3:0] a,      // input data, fixed-point format ufix(4,4)
    output [4:0] z      // output data, fixed-point format ufix(5,4)
);

// Local signals/variables
reg [4:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a)
        4'd0: lut = 5'd16;
        4'd1: lut = 5'd17;
        4'd2: lut = 5'd17;
        4'd3: lut = 5'd18;
        4'd4: lut = 5'd19;
        4'd5: lut = 5'd20;
        4'd6: lut = 5'd21;
        4'd7: lut = 5'd22;
        4'd8: lut = 5'd23;
        4'd9: lut = 5'd24;
        4'd10: lut = 5'd25;
        4'd11: lut = 5'd26;
        4'd12: lut = 5'd27;
        4'd13: lut = 5'd28;
        4'd14: lut = 5'd29;
        4'd15: lut = 5'd31;
        default: lut = 5'd0;
    endcase
end

assign z = lut;

endmodule
