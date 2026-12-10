//==============================================================================
// mfu_tan_w20.v
//
// Combinational tangent approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_tan_w20 (
    input [19:0] a,     // input data, fixed-point format ufix(20,22)
    output [19:0] z     // output data, fixed-point format ufix(20,20)
);

// Local constants
localparam [50:0] ROUND_BIAS = 51'd536870912;


// Local signals/variables
reg [48:0] coeff;
wire [5:0] segment;
wire [13:0] remainder;
wire [21:0] base_coeff;
wire [17:0] delta_coeff;
wire [8:0] sag_coeff;
wire [14:0] remainder_complement;
wire [31:0] delta_product;
wire [45:0] delta_term;
wire [22:0] sag_rem_product;
wire [37:0] sag_product;
wire [39:0] sag_term;
wire [49:0] base_term;
wire [50:0] interpolated;
wire [50:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        6'd0: coeff = 49'h0000001922401;
        6'd1: coeff = 49'h0064891924403;
        6'd2: coeff = 49'h00c91a1928205;
        6'd3: coeff = 49'h012dba992e007;
        6'd4: coeff = 49'h0192729935c09;
        6'd5: coeff = 49'h01f749993f80b;
        6'd6: coeff = 49'h025c47194b20d;
        6'd7: coeff = 49'h02c1741958e0f;
        6'd8: coeff = 49'h0326d79968a11;
        6'd9: coeff = 49'h038c7a197a613;
        6'd10: coeff = 49'h03f263198e215;
        6'd11: coeff = 49'h04589b99a3e17;
        6'd12: coeff = 49'h04bf2b19bbe19;
        6'd13: coeff = 49'h05261a99d601b;
        6'd14: coeff = 49'h058d7299f221d;
        6'd15: coeff = 49'h05f53b1a10a20;
        6'd16: coeff = 49'h065d7d9a31422;
        6'd17: coeff = 49'h06c6429a54224;
        6'd18: coeff = 49'h072f931a79826;
        6'd19: coeff = 49'h0799791aa1029;
        6'd20: coeff = 49'h0803fd1acb22b;
        6'd21: coeff = 49'h086f299af7a2e;
        6'd22: coeff = 49'h08db081b26a30;
        6'd23: coeff = 49'h0947a31b58633;
        6'd24: coeff = 49'h09b5041b8ca36;
        6'd25: coeff = 49'h0a23369bc3c38;
        6'd26: coeff = 49'h0a92459bfd83b;
        6'd27: coeff = 49'h0b023b9c3a63e;
        6'd28: coeff = 49'h0b73251c7a241;
        6'd29: coeff = 49'h0be50d9cbce44;
        6'd30: coeff = 49'h0c58011d02e48;
        6'd31: coeff = 49'h0ccc0c9d4c24b;
        6'd32: coeff = 49'h0d413d1d98c4e;
        6'd33: coeff = 49'h0db7a01de8e52;
        6'd34: coeff = 49'h0e2f439e3ca56;
        6'd35: coeff = 49'h0ea8369e94459;
        6'd36: coeff = 49'h0f22871eefa5d;
        6'd37: coeff = 49'h0f9e459f4f062;
        6'd38: coeff = 49'h101b819fb2a66;
        6'd39: coeff = 49'h109a4ca01aa6a;
        6'd40: coeff = 49'h111ab7208746f;
        6'd41: coeff = 49'h119cd420f8874;
        6'd42: coeff = 49'h1220b6216ea79;
        6'd43: coeff = 49'h12a670a1ea07e;
        6'd44: coeff = 49'h132e18a26aa83;
        6'd45: coeff = 49'h13b7c322f0e89;
        6'd46: coeff = 49'h144387237d08f;
        6'd47: coeff = 49'h14d17b240f495;
        6'd48: coeff = 49'h1561b824a7e9c;
        6'd49: coeff = 49'h15f45825474a3;
        6'd50: coeff = 49'h16897525edcaa;
        6'd51: coeff = 49'h17212c269b8b2;
        6'd52: coeff = 49'h17bb9a27512ba;
        6'd53: coeff = 49'h1858de280eec2;
        6'd54: coeff = 49'h18f919a8d52cb;
        6'd55: coeff = 49'h199c6e29a48d4;
        6'd56: coeff = 49'h1a43002a7d8de;
        6'd57: coeff = 49'h1aecf62b608e8;
        6'd58: coeff = 49'h1b9a782c4e2f3;
        6'd59: coeff = 49'h1c4bb02d46eff;
        6'd60: coeff = 49'h1d00cc2e4bd0b;
        6'd61: coeff = 49'h1db9faaf5d118;
        6'd62: coeff = 49'h1e776eb07bd26;
        6'd63: coeff = 49'h1f395db1a8b34;
        default: coeff = 49'd0;
    endcase
end

assign base_coeff = coeff[48:27];
assign delta_coeff = coeff[26:9];
assign sag_coeff = coeff[8:0];
assign segment = a[19:14];
assign remainder = a[13:0];
assign remainder_complement = 15'd16384 - {1'b0, remainder};
assign delta_product = {14'd0, delta_coeff} * remainder;
assign delta_term = {delta_product, 14'd0};
assign sag_rem_product = {14'd0, sag_coeff} * remainder;
assign sag_product = {15'd0, sag_rem_product} * remainder_complement;
assign sag_term = {sag_product, 2'd0};
assign base_term = {base_coeff, 28'd0};
assign interpolated = {1'b0, base_term} + {5'd0, delta_term} - {11'd0, sag_term};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[49:30];

endmodule
