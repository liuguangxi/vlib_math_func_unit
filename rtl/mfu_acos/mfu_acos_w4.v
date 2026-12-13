//==============================================================================
// mfu_acos_w4.v
//
// Combinational inverse cosine approximation for parameter w = 4.
//==============================================================================


module mfu_acos_w4 (
    input [3:0] a,      // input data, fixed-point format ufix(4,4)
    output [4:0] z      // output data, fixed-point format ufix(5,5)
);

// Local signals/variables
reg [4:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a)
        4'd0: lut = 5'd16;
        4'd1: lut = 5'd15;
        4'd2: lut = 5'd15;
        4'd3: lut = 5'd14;
        4'd4: lut = 5'd13;
        4'd5: lut = 5'd13;
        4'd6: lut = 5'd12;
        4'd7: lut = 5'd11;
        4'd8: lut = 5'd11;
        4'd9: lut = 5'd10;
        4'd10: lut = 5'd9;
        4'd11: lut = 5'd8;
        4'd12: lut = 5'd7;
        4'd13: lut = 5'd6;
        4'd14: lut = 5'd5;
        4'd15: lut = 5'd4;
        default: lut = 5'd0;
    endcase
end

assign z = lut;

endmodule
