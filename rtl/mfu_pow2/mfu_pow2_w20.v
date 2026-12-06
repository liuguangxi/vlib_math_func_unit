//==============================================================================
// mfu_pow2_w20.v
//
// Combinational base-2 exponential approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_pow2_w20 (
    input [19:0] a,     // input data, fixed-point format ufix(20,20)
    output [20:0] z     // output data, fixed-point format ufix(21,20)
);

// Local constants
localparam [51:0] ROUND_BIAS = 52'd536870912;


// Local signals/variables
reg [46:0] coeff;
wire [22:0] base_coeff;
wire [16:0] delta_coeff;
wire [6:0] curve_coeff;
wire [5:0] segment;
wire [13:0] remainder;
wire [14:0] remainder_complement;
wire [30:0] delta_product;
wire [20:0] curve_rem_product;
wire [35:0] curve_product;
wire [37:0] curve_term;
wire [50:0] base_term;
wire [44:0] delta_term;
wire [51:0] interpolated;
wire [51:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        6'd0: coeff = 47'h4000005934be;
        6'd1: coeff = 47'h40b2695a2d3f;
        6'd2: coeff = 47'h4166c35b28bf;
        6'd3: coeff = 47'h421d145c26c0;
        6'd4: coeff = 47'h42d5625d27c1;
        6'd5: coeff = 47'h438fb15e2b41;
        6'd6: coeff = 47'h444c075f31c2;
        6'd7: coeff = 47'h450a6b603b43;
        6'd8: coeff = 47'h45cae16147c3;
        6'd9: coeff = 47'h468d706256c4;
        6'd10: coeff = 47'h47521d6368c5;
        6'd11: coeff = 47'h4818ee647e46;
        6'd12: coeff = 47'h48e1ea659646;
        6'd13: coeff = 47'h49ad1666b147;
        6'd14: coeff = 47'h4a7a7867cfc8;
        6'd15: coeff = 47'h4b4a1768f149;
        6'd16: coeff = 47'h4c1bf86a15ca;
        6'd17: coeff = 47'h4cf0236b3d4a;
        6'd18: coeff = 47'h4dc69d6c684b;
        6'd19: coeff = 47'h4e9f6d6d964c;
        6'd20: coeff = 47'h4f7a996ec7cd;
        6'd21: coeff = 47'h5058296ffcce;
        6'd22: coeff = 47'h5138227134ce;
        6'd23: coeff = 47'h521a8b72704f;
        6'd24: coeff = 47'h52ff6b73afd0;
        6'd25: coeff = 47'h53e6ca74f251;
        6'd26: coeff = 47'h54d0ad763852;
        6'd27: coeff = 47'h55bd1d7781d3;
        6'd28: coeff = 47'h56ac1f78ced4;
        6'd29: coeff = 47'h579dbc7a1f55;
        6'd30: coeff = 47'h5891fb7b73d6;
        6'd31: coeff = 47'h5988e27ccc57;
        6'd32: coeff = 47'h5a827a7e27d7;
        6'd33: coeff = 47'h5b7ec97f87d8;
        6'd34: coeff = 47'h5c7dd880eb59;
        6'd35: coeff = 47'h5d7fad82525a;
        6'd36: coeff = 47'h5e845283bddb;
        6'd37: coeff = 47'h5f8bcd852d5c;
        6'd38: coeff = 47'h60962686a05d;
        6'd39: coeff = 47'h61a3668817de;
        6'd40: coeff = 47'h62b3958992df;
        6'd41: coeff = 47'h63c6ba8b1260;
        6'd42: coeff = 47'h64dcdf8c9661;
        6'd43: coeff = 47'h65f60a8e1e63;
        6'd44: coeff = 47'h6712468faa64;
        6'd45: coeff = 47'h68319a913ae5;
        6'd46: coeff = 47'h69540f92cfe6;
        6'd47: coeff = 47'h6a79ad9468e7;
        6'd48: coeff = 47'h6ba27e960668;
        6'd49: coeff = 47'h6cce8b97a8e9;
        6'd50: coeff = 47'h6dfddc994f6a;
        6'd51: coeff = 47'h6f307a9afaeb;
        6'd52: coeff = 47'h70666f9caaed;
        6'd53: coeff = 47'h719fc59e5fee;
        6'd54: coeff = 47'h72dc83a0196f;
        6'd55: coeff = 47'h741cb5a1d770;
        6'd56: coeff = 47'h756063a39af1;
        6'd57: coeff = 47'h76a798a562f3;
        6'd58: coeff = 47'h77f25da72ff4;
        6'd59: coeff = 47'h7940bca901f5;
        6'd60: coeff = 47'h7a92bfaad8f6;
        6'd61: coeff = 47'h7be870acb578;
        6'd62: coeff = 47'h7d41d9ae96f9;
        6'd63: coeff = 47'h7e9f06b07d7a;
        default: coeff = 47'd0;
    endcase
end

assign segment = a[19:14];
assign remainder = a[13:0];
assign remainder_complement = 15'd16384 - {1'b0, remainder};
assign base_coeff = coeff[46:24];
assign delta_coeff = coeff[23:7];
assign curve_coeff = coeff[6:0];
assign delta_product = {14'd0, delta_coeff} * {17'd0, remainder};
assign curve_rem_product = {14'd0, curve_coeff} * {7'd0, remainder};
assign curve_product = {15'd0, curve_rem_product} * {21'd0, remainder_complement};
assign curve_term = {curve_product, 2'd0};
assign base_term = {base_coeff, 28'd0};
assign delta_term = {delta_product, 14'd0};
assign interpolated = {1'b0, base_term} + {7'd0, delta_term} - {14'd0, curve_term};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[50:30];

endmodule
