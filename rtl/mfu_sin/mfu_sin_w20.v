//==============================================================================
// mfu_sin_w20.v
//
// Combinational sine approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_sin_w20 (
    input [19:0] a,             // input data, fixed-point format ufix(20,19)
    output signed [20:0] z      // output data, fixed-point format sfix(21,19)
);

// Local constants
localparam [45:0] ROUND_BIAS = 46'd33554432;


// Local signals/variables
wire [17:0] folded_phase;
wire [5:0] segment;
wire [11:0] remainder;
wire [12:0] remainder_complement;
reg [47:0] coeff;
wire [21:0] base_coeff;
wire [17:0] delta_coeff;
wire [7:0] curve_coeff;
wire [29:0] delta_product;
wire [41:0] delta_term;
wire [19:0] curve_rem_product;
wire [32:0] curve_product;
wire [35:0] curve_term;
wire [45:0] base_term;
wire [45:0] interpolated;
wire [45:0] rounded_interpolated;


// Coefficient lookup
always @(*) begin
    case (segment)
        6'd0: coeff = {22'd0, 18'd51467, 8'd2};
        6'd1: coeff = {22'd51467, 18'd51436, 8'd6};
        6'd2: coeff = {22'd102902, 18'd51374, 8'd10};
        6'd3: coeff = {22'd154276, 18'd51281, 8'd14};
        6'd4: coeff = {22'd205557, 18'd51157, 8'd17};
        6'd5: coeff = {22'd256714, 18'd51002, 8'd21};
        6'd6: coeff = {22'd307716, 18'd50817, 8'd25};
        6'd7: coeff = {22'd358533, 18'd50601, 8'd29};
        6'd8: coeff = {22'd409134, 18'd50355, 8'd33};
        6'd9: coeff = {22'd459489, 18'd50078, 8'd36};
        6'd10: coeff = {22'd509566, 18'd49771, 8'd40};
        6'd11: coeff = {22'd559337, 18'd49434, 8'd44};
        6'd12: coeff = {22'd608771, 18'd49067, 8'd48};
        6'd13: coeff = {22'd657838, 18'd48671, 8'd51};
        6'd14: coeff = {22'd706509, 18'd48245, 8'd55};
        6'd15: coeff = {22'd754755, 18'd47791, 8'd59};
        6'd16: coeff = {22'd802545, 18'd47307, 8'd62};
        6'd17: coeff = {22'd849853, 18'd46795, 8'd66};
        6'd18: coeff = {22'd896648, 18'd46255, 8'd69};
        6'd19: coeff = {22'd942903, 18'd45687, 8'd73};
        6'd20: coeff = {22'd988591, 18'd45092, 8'd76};
        6'd21: coeff = {22'd1033682, 18'd44469, 8'd80};
        6'd22: coeff = {22'd1078152, 18'd43820, 8'd83};
        6'd23: coeff = {22'd1121971, 18'd43144, 8'd86};
        6'd24: coeff = {22'd1165115, 18'd42442, 8'd89};
        6'd25: coeff = {22'd1207557, 18'd41715, 8'd93};
        6'd26: coeff = {22'd1249272, 18'd40962, 8'd96};
        6'd27: coeff = {22'd1290234, 18'd40185, 8'd99};
        6'd28: coeff = {22'd1330419, 18'd39384, 8'd102};
        6'd29: coeff = {22'd1369803, 18'd38558, 8'd105};
        6'd30: coeff = {22'd1408361, 18'd37710, 8'd107};
        6'd31: coeff = {22'd1446071, 18'd36839, 8'd110};
        6'd32: coeff = {22'd1482910, 18'd35946, 8'd113};
        6'd33: coeff = {22'd1518856, 18'd35031, 8'd116};
        6'd34: coeff = {22'd1553887, 18'd34095, 8'd118};
        6'd35: coeff = {22'd1587982, 18'd33138, 8'd121};
        6'd36: coeff = {22'd1621120, 18'd32162, 8'd123};
        6'd37: coeff = {22'd1653282, 18'd31166, 8'd126};
        6'd38: coeff = {22'd1684448, 18'd30151, 8'd128};
        6'd39: coeff = {22'd1714600, 18'd29119, 8'd130};
        6'd40: coeff = {22'd1743718, 18'd28068, 8'd132};
        6'd41: coeff = {22'd1771786, 18'd27001, 8'd134};
        6'd42: coeff = {22'd1798787, 18'd25917, 8'd136};
        6'd43: coeff = {22'd1824705, 18'd24818, 8'd138};
        6'd44: coeff = {22'd1849523, 18'd23704, 8'd140};
        6'd45: coeff = {22'd1873227, 18'd22576, 8'd142};
        6'd46: coeff = {22'd1895803, 18'd21434, 8'd144};
        6'd47: coeff = {22'd1917237, 18'd20279, 8'd145};
        6'd48: coeff = {22'd1937516, 18'd19112, 8'd147};
        6'd49: coeff = {22'd1956628, 18'd17933, 8'd148};
        6'd50: coeff = {22'd1974561, 18'd16744, 8'd149};
        6'd51: coeff = {22'd1991305, 18'd15544, 8'd151};
        6'd52: coeff = {22'd2006849, 18'd14336, 8'd152};
        6'd53: coeff = {22'd2021185, 18'd13118, 8'd153};
        6'd54: coeff = {22'd2034303, 18'd11893, 8'd154};
        6'd55: coeff = {22'd2046196, 18'd10660, 8'd154};
        6'd56: coeff = {22'd2056856, 18'd9421, 8'd155};
        6'd57: coeff = {22'd2066277, 18'd8177, 8'd156};
        6'd58: coeff = {22'd2074453, 18'd6927, 8'd156};
        6'd59: coeff = {22'd2081380, 18'd5673, 8'd157};
        6'd60: coeff = {22'd2087054, 18'd4416, 8'd157};
        6'd61: coeff = {22'd2091470, 18'd3156, 8'd158};
        6'd62: coeff = {22'd2094626, 18'd1894, 8'd158};
        6'd63: coeff = {22'd2096520, 18'd632, 8'd158};
        default: coeff = 48'd0;
    endcase
end

assign folded_phase = (a[18]) ? -a[17:0] : a[17:0];
assign segment = folded_phase[17:12];
assign remainder = folded_phase[11:0];
assign remainder_complement = 13'd4096 - {1'b0, remainder};
assign base_coeff = coeff[47:26];
assign delta_coeff = coeff[25:8];
assign curve_coeff = coeff[7:0];
assign delta_product = delta_coeff * remainder;
assign delta_term = {delta_product, 12'd0};
assign curve_rem_product = curve_coeff * remainder;
assign curve_product = curve_rem_product * remainder_complement;
assign curve_term = {curve_product, 2'd0};
assign base_term = {base_coeff, 24'd0};
assign interpolated = base_term + {4'd0, delta_term} + curve_term;
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = (a[18:0] == 19'd262144) ? $signed({a[19], 20'd524288}) :
           (a[19]) ? -$signed({1'b0, rounded_interpolated[45:26]}) :
           $signed({1'b0, rounded_interpolated[45:26]});

endmodule
