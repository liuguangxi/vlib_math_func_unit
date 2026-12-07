//==============================================================================
// mfu_recip_w20.v
//
// Combinational reciprocal approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_recip_w20 (
    input [20:0] a,     // input data, a[20] must be 1, fixed-point format ufix(21,20)
    output [20:0] z     // output data, fixed-point format ufix(21,20)
);

// Local constants
localparam [50:0] ROUND_BIAS = 51'd536870912;


// Local signals/variables
reg [46:0] coeff;
wire [22:0] base_coeff;
wire [15:0] delta_coeff;
wire [7:0] curve_coeff;
wire [5:0] segment;
wire [13:0] remainder;
wire [14:0] remainder_complement;
wire [29:0] delta_product;
wire [21:0] curve_rem_product;
wire [36:0] curve_product;
wire [50:0] base_term;
wire [50:0] delta_term;
wire [50:0] curve_term;
wire [50:0] interpolated;
wire [50:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        6'd0: coeff = 47'h400000fc10fa;
        6'd1: coeff = 47'h3f03f0f46cef;
        6'd2: coeff = 47'h3e0f84ed21e4;
        6'd3: coeff = 47'h3d2263e627da;
        6'd4: coeff = 47'h3c3c3cdf7bd1;
        6'd5: coeff = 47'h3b5cc1d919c8;
        6'd6: coeff = 47'h3a83a8d2fbc0;
        6'd7: coeff = 47'h39b0adcd1fb8;
        6'd8: coeff = 47'h38e38ec780b0;
        6'd9: coeff = 47'h381c0ec21ca9;
        6'd10: coeff = 47'h3759f2bcefa2;
        6'd11: coeff = 47'h369d03b7f69c;
        6'd12: coeff = 47'h35e50db32f96;
        6'd13: coeff = 47'h3531dfae9790;
        6'd14: coeff = 47'h348348aa2b8b;
        6'd15: coeff = 47'h33d91da5ea86;
        6'd16: coeff = 47'h333333a1d181;
        6'd17: coeff = 47'h3291629ddf7c;
        6'd18: coeff = 47'h31f3839a1178;
        6'd19: coeff = 47'h315972966673;
        6'd20: coeff = 47'h30c30c92dc6f;
        6'd21: coeff = 47'h3030308f726b;
        6'd22: coeff = 47'h2fa0bf8c2668;
        6'd23: coeff = 47'h2f149988f664;
        6'd24: coeff = 47'h2e8ba385e261;
        6'd25: coeff = 47'h2e05c182e95e;
        6'd26: coeff = 47'h2d82d880085b;
        6'd27: coeff = 47'h2d02d07d3f58;
        6'd28: coeff = 47'h2c85917a8e55;
        6'd29: coeff = 47'h2c0b0377f252;
        6'd30: coeff = 47'h2b9310756c50;
        6'd31: coeff = 47'h2b1da472fa4d;
        6'd32: coeff = 47'h2aaaab709b4b;
        6'd33: coeff = 47'h2a3a106e4f48;
        6'd34: coeff = 47'h29cbc16c1446;
        6'd35: coeff = 47'h295fad69eb44;
        6'd36: coeff = 47'h28f5c367d242;
        6'd37: coeff = 47'h288df165c940;
        6'd38: coeff = 47'h28282863cf3e;
        6'd39: coeff = 47'h27c45961e33d;
        6'd40: coeff = 47'h27627660063b;
        6'd41: coeff = 47'h2702705e3639;
        6'd42: coeff = 47'h26a43a5c7338;
        6'd43: coeff = 47'h2647c75abd36;
        6'd44: coeff = 47'h25ed09591335;
        6'd45: coeff = 47'h2593f7577433;
        6'd46: coeff = 47'h253c8255e132;
        6'd47: coeff = 47'h24e6a1545830;
        6'd48: coeff = 47'h24924952da2f;
        6'd49: coeff = 47'h243f6f51662e;
        6'd50: coeff = 47'h23ee094ffc2d;
        6'd51: coeff = 47'h239e0d4e9b2c;
        6'd52: coeff = 47'h234f734d432a;
        6'd53: coeff = 47'h2302304bf329;
        6'd54: coeff = 47'h22b63d4aad28;
        6'd55: coeff = 47'h226b90496e27;
        6'd56: coeff = 47'h222222483726;
        6'd57: coeff = 47'h21d9eb470825;
        6'd58: coeff = 47'h2192e345e125;
        6'd59: coeff = 47'h214d0244c024;
        6'd60: coeff = 47'h21084243a623;
        6'd61: coeff = 47'h20c49c429422;
        6'd62: coeff = 47'h208208418721;
        6'd63: coeff = 47'h204081408120;
        default: coeff = 47'd0;
    endcase
end

assign segment = a[19:14];
assign remainder = a[13:0];
assign remainder_complement = 15'd16384 - {1'b0, remainder};
assign base_coeff = coeff[46:24];
assign delta_coeff = coeff[23:8];
assign curve_coeff = coeff[7:0];
assign delta_product = delta_coeff * remainder;
assign curve_rem_product = curve_coeff * remainder;
assign curve_product = curve_rem_product * remainder_complement;
assign base_term = {base_coeff, 28'd0};
assign delta_term = {7'd0, delta_product, 14'd0};
assign curve_term = {12'd0, curve_product, 2'd0};
assign interpolated = base_term - delta_term - curve_term;
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[50:30];

endmodule
