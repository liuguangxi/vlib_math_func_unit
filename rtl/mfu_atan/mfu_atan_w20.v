//==============================================================================
// mfu_atan_w20.v
//
// Combinational inverse tangent approximation for parameter w = 20.
//==============================================================================


module mfu_atan_w20 (
    input [19:0] a,     // input data, fixed-point format ufix(20,20)
    output [19:0] z     // output data, fixed-point format ufix(20,22)
);

// Local constants
localparam [49:0] ROUND_BIAS = 50'd536870912;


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
wire [49:0] interpolated;
wire [49:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        6'd0: coeff = 49'h00000028bd803;
        6'd1: coeff = 49'h00a2f628b8808;
        6'd2: coeff = 49'h0145d828ae40d;
        6'd3: coeff = 49'h01e891289f212;
        6'd4: coeff = 49'h028b0da88ae17;
        6'd5: coeff = 49'h032d38a871c1c;
        6'd6: coeff = 49'h03ceffa853c20;
        6'd7: coeff = 49'h04704ea830e25;
        6'd8: coeff = 49'h051112280962a;
        6'd9: coeff = 49'h05b137a7dd62e;
        6'd10: coeff = 49'h0650aca7acc33;
        6'd11: coeff = 49'h06ef602778037;
        6'd12: coeff = 49'h078d40273f03b;
        6'd13: coeff = 49'h082a3ba701e3f;
        6'd14: coeff = 49'h08c64326c1043;
        6'd15: coeff = 49'h096147267c646;
        6'd16: coeff = 49'h09fb38a63424a;
        6'd17: coeff = 49'h0a940925e8a4d;
        6'd18: coeff = 49'h0b2baba599e50;
        6'd19: coeff = 49'h0bc213a548453;
        6'd20: coeff = 49'h0c573424f3c56;
        6'd21: coeff = 49'h0ceb03249c858;
        6'd22: coeff = 49'h0d7d752442e5b;
        6'd23: coeff = 49'h0e0e8123e725d;
        6'd24: coeff = 49'h0e9e1d238925f;
        6'd25: coeff = 49'h0f2c41a329661;
        6'd26: coeff = 49'h0fb8e722c7c62;
        6'd27: coeff = 49'h1044062264c64;
        6'd28: coeff = 49'h10cd992200465;
        6'd29: coeff = 49'h11559a219aa66;
        6'd30: coeff = 49'h11dc042133e67;
        6'd31: coeff = 49'h1260d420cc668;
        6'd32: coeff = 49'h12e4052064069;
        6'd33: coeff = 49'h1365959ffb269;
        6'd34: coeff = 49'h13e5821f91e69;
        6'd35: coeff = 49'h1463c99f2846a;
        6'd36: coeff = 49'h14e06a9ebe86a;
        6'd37: coeff = 49'h155b649e54a6a;
        6'd38: coeff = 49'h15d4b71deae6a;
        6'd39: coeff = 49'h164c621d81469;
        6'd40: coeff = 49'h16c2671d17e69;
        6'd41: coeff = 49'h1736c69caee69;
        6'd42: coeff = 49'h17a9821c46668;
        6'd43: coeff = 49'h181a9c1bde868;
        6'd44: coeff = 49'h188a159b77267;
        6'd45: coeff = 49'h18f7f29b10866;
        6'd46: coeff = 49'h1964349aaaa65;
        6'd47: coeff = 49'h19cedf1a45a65;
        6'd48: coeff = 49'h1a37f619e1864;
        6'd49: coeff = 49'h1a9f7c197e663;
        6'd50: coeff = 49'h1b0575991c262;
        6'd51: coeff = 49'h1b69e618bb061;
        6'd52: coeff = 49'h1bccd2185ae60;
        6'd53: coeff = 49'h1c2e3d97fbe5e;
        6'd54: coeff = 49'h1c8e2d179e25d;
        6'd55: coeff = 49'h1ceca5974165c;
        6'd56: coeff = 49'h1d49ab16e5e5b;
        6'd57: coeff = 49'h1da543168ba5a;
        6'd58: coeff = 49'h1dff719632a58;
        6'd59: coeff = 49'h1e583c15dac57;
        6'd60: coeff = 49'h1eafa71584456;
        6'd61: coeff = 49'h1f05b8152ee55;
        6'd62: coeff = 49'h1f5a7414dae53;
        6'd63: coeff = 49'h1faddf9488252;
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
assign interpolated = base_term + {4'd0, delta_term} + {10'd0, sag_term};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[49:30];

endmodule
