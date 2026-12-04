//==============================================================================
// mfu_log2_w20.v
//
// Combinational base-2 logarithm approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_log2_w20 (
    // Data interface
    input [20:0] a,     // input data, a[20] must be 1, fixed-point format ufix(21,20)
    output [19:0] z     // output data, fixed-point format ufix(20,20)
);

// Local constants
localparam [51:0] ROUND_BIAS = 52'd536870912;


// Local signals/variables
reg [50:0] coeff;
wire [22:0] base_coeff;
wire [16:0] delta_coeff;
wire [10:0] curve_coeff;
wire [5:0] segment;
wire [13:0] remainder;
wire [14:0] remainder_complement;
wire [44:0] delta_product;
wire [24:0] curve_rem_product;
wire [39:0] curve_product;
wire [41:0] curve_term;
wire [51:0] base_term;
wire [51:0] delta_term;
wire [51:0] interpolated;
wire [51:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        6'd0: coeff = 51'h000000b73c8b6;
        6'd1: coeff = 51'h016e79b4708b0;
        6'd2: coeff = 51'h02d75ab1ba0ab;
        6'd3: coeff = 51'h043aceaf180a6;
        6'd4: coeff = 51'h0598feac898a1;
        6'd5: coeff = 51'h06f211aa0e09d;
        6'd6: coeff = 51'h08462ca7a4898;
        6'd7: coeff = 51'h099575a54c094;
        6'd8: coeff = 51'h0ae00da304890;
        6'd9: coeff = 51'h0c2616a0cc88c;
        6'd10: coeff = 51'h0d67af9ea4088;
        6'd11: coeff = 51'h0ea4f79c8a085;
        6'd12: coeff = 51'h0fde0b9a7e081;
        6'd13: coeff = 51'h111308988007e;
        6'd14: coeff = 51'h124408968e87b;
        6'd15: coeff = 51'h13712594a9878;
        6'd16: coeff = 51'h149a7892d1075;
        6'd17: coeff = 51'h15c01a9104072;
        6'd18: coeff = 51'h16e2228f4206f;
        6'd19: coeff = 51'h1800a58d8a86c;
        6'd20: coeff = 51'h191bbb8bde06a;
        6'd21: coeff = 51'h1a33768a3b067;
        6'd22: coeff = 51'h1b47ec88a2065;
        6'd23: coeff = 51'h1c59308712063;
        6'd24: coeff = 51'h1d6754858b861;
        6'd25: coeff = 51'h1e726b840d85e;
        6'd26: coeff = 51'h1f7a85829805c;
        6'd27: coeff = 51'h207fb5812a85a;
        6'd28: coeff = 51'h21820a7fc5058;
        6'd29: coeff = 51'h2281947e67057;
        6'd30: coeff = 51'h237e627d10855;
        6'd31: coeff = 51'h2478847bc1853;
        6'd32: coeff = 51'h2570077a79051;
        6'd33: coeff = 51'h2664f97937850;
        6'd34: coeff = 51'h27576877fc84e;
        6'd35: coeff = 51'h28476176c804c;
        6'd36: coeff = 51'h2934f1759904b;
        6'd37: coeff = 51'h2a20237470849;
        6'd38: coeff = 51'h2b0904734e048;
        6'd39: coeff = 51'h2befa07230847;
        6'd40: coeff = 51'h2cd4017119045;
        6'd41: coeff = 51'h2db6337006844;
        6'd42: coeff = 51'h2e96406ef9043;
        6'd43: coeff = 51'h2f74326df1041;
        6'd44: coeff = 51'h3050146ced840;
        6'd45: coeff = 51'h3129ef6bef03f;
        6'd46: coeff = 51'h3201cc6af483e;
        6'd47: coeff = 51'h32d7b669ff03d;
        6'd48: coeff = 51'h33abb4690e03c;
        6'd49: coeff = 51'h347dd0682103b;
        6'd50: coeff = 51'h354e12673803a;
        6'd51: coeff = 51'h361c826653839;
        6'd52: coeff = 51'h36e9296572838;
        6'd53: coeff = 51'h37b40e6495837;
        6'd54: coeff = 51'h387d3963bc036;
        6'd55: coeff = 51'h3944b262e6835;
        6'd56: coeff = 51'h3a0a7f6214834;
        6'd57: coeff = 51'h3acea86146033;
        6'd58: coeff = 51'h3b9133607a832;
        6'd59: coeff = 51'h3c52285fb2832;
        6'd60: coeff = 51'h3d118d5eed831;
        6'd61: coeff = 51'h3dcf695e2c030;
        6'd62: coeff = 51'h3e8bc15d6d82f;
        6'd63: coeff = 51'h3f469c5cb202f;
        default: coeff = 51'd0;
    endcase
end

assign segment = a[19:14];
assign remainder = a[13:0];
assign remainder_complement = 15'd16384 - {1'b0, remainder};
assign base_coeff = coeff[50:28];
assign delta_coeff = coeff[27:11];
assign curve_coeff = coeff[10:0];
assign delta_product = ({delta_coeff, 14'd0} * remainder);
assign curve_rem_product = curve_coeff * remainder;
assign curve_product = curve_rem_product * remainder_complement;
assign curve_term = {curve_product, 2'd0};
assign base_term = {1'b0, base_coeff, 28'd0};
assign delta_term = {7'd0, delta_product};
assign interpolated = base_term + delta_term + {10'd0, curve_term};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[49:30];

endmodule
