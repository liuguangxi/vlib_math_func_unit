//==============================================================================
// mfu_asin_w16.v
//
// Combinational inverse sine approximation for parameter w = 16.
//==============================================================================


module mfu_asin_w16 (
    input [15:0] a,     // input data, fixed-point format ufix(16,16)
    output [15:0] z     // output data, fixed-point format ufix(16,17)
);

// Local constants
localparam [49:0] ROUND_BIAS = 50'd8589934592;


// Local signals/variables
reg [6:0] segment;
reg [15:0] t_q;
reg [42:0] coeff;
wire [17:0] coeff_a;
wire [13:0] coeff_b;
wire [10:0] coeff_c;
wire [49:0] base_term;
wire [29:0] product_b;
wire [45:0] term_b;
wire [26:0] product_c1;
wire [42:0] product_c2;
wire [49:0] polynomial;
wire [49:0] rounded_polynomial;


// Determine the nonuniform group, subsegment, and normalized coordinate
always @(*) begin
    casez (a)
        16'b0???????????????: begin
            segment = {4'd0, a[14:12]};
            t_q = {a[11:0], 4'd0};
        end
        16'b10??????????????: begin
            segment = {4'd1, a[13:11]};
            t_q = {a[10:0], 5'd0};
        end
        16'b110?????????????: begin
            segment = {4'd2, a[12:10]};
            t_q = {a[9:0], 6'd0};
        end
        16'b1110????????????: begin
            segment = {4'd3, a[11:9]};
            t_q = {a[8:0], 7'd0};
        end
        16'b11110???????????: begin
            segment = {4'd4, a[10:8]};
            t_q = {a[7:0], 8'd0};
        end
        16'b111110??????????: begin
            segment = {4'd5, a[9:7]};
            t_q = {a[6:0], 9'd0};
        end
        16'b1111110?????????: begin
            segment = {4'd6, a[8:6]};
            t_q = {a[5:0], 10'd0};
        end
        16'b11111110????????: begin
            segment = {4'd7, a[7:5]};
            t_q = {a[4:0], 11'd0};
        end
        16'b111111110???????: begin
            segment = {4'd8, a[6:4]};
            t_q = {a[3:0], 12'd0};
        end
        16'b1111111110??????: begin
            segment = {4'd9, a[5:3]};
            t_q = {a[2:0], 13'd0};
        end
        16'b11111111110?????: begin
            segment = {4'd10, a[4:2]};
            t_q = {a[1:0], 14'd0};
        end
        16'b111111111110????: begin
            segment = {4'd11, a[3:1]};
            t_q = {a[0], 15'd0};
        end
        16'b111111111111????: begin
            segment = {4'd12, a[3:1]};
            t_q = {a[0], 15'd0};
        end
        default: begin
            segment = 7'd0;
            t_q = 16'd0;
        end
    endcase
end


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        7'd0: coeff = 43'h0000145c80c;
        7'd1: coeff = 43'h0518b467020;
        7'd2: coeff = 43'h0a367487034;
        7'd3: coeff = 43'h0f5eb4bb84c;
        7'd4: coeff = 43'h14973508068;
        7'd5: coeff = 43'h19e6156f088;
        7'd6: coeff = 43'h1f52d5f70ac;
        7'd7: coeff = 43'h24e636a48dc;
        7'd8: coeff = 43'h2aaaabc1844;
        7'd9: coeff = 43'h2da3ac0504c;
        7'd10: coeff = 43'h30ae6c50858;
        7'd11: coeff = 43'h33cd6ca7864;
        7'd12: coeff = 43'h3703cd0a874;
        7'd13: coeff = 43'h3a54ed7d888;
        7'd14: coeff = 43'h3dc54e048a0;
        7'd15: coeff = 43'h415a6ea38c0;
        7'd16: coeff = 43'h451b47b2838;
        7'd17: coeff = 43'h470ee7eb03c;
        7'd18: coeff = 43'h49112828844;
        7'd19: coeff = 43'h4b23c86c850;
        7'd20: coeff = 43'h4d48e8bc058;
        7'd21: coeff = 43'h4f830914868;
        7'd22: coeff = 43'h51d5097c078;
        7'd23: coeff = 43'h544309f3090;
        7'd24: coeff = 43'h56d1c543028;
        7'd25: coeff = 43'h5827856c82c;
        7'd26: coeff = 43'h59882598834;
        7'd27: coeff = 43'h5af4c5cd038;
        7'd28: coeff = 43'h5c6ee606040;
        7'd29: coeff = 43'h5df8664604c;
        7'd30: coeff = 43'h5f936691058;
        7'd31: coeff = 43'h6142a6e8068;
        7'd32: coeff = 43'h6309a3a981c;
        7'd33: coeff = 43'h63f783c6820;
        7'd34: coeff = 43'h64ed23e7824;
        7'd35: coeff = 43'h65eb840c028;
        7'd36: coeff = 43'h66f38434030;
        7'd37: coeff = 43'h68068464034;
        7'd38: coeff = 43'h69262498040;
        7'd39: coeff = 43'h6a5424d8048;
        7'd40: coeff = 43'h6b932291814;
        7'd41: coeff = 43'h6c3a02a6018;
        7'd42: coeff = 43'h6ce682bc81c;
        7'd43: coeff = 43'h6d9922d801c;
        7'd44: coeff = 43'h6e52a2f5820;
        7'd45: coeff = 43'h6f140315028;
        7'd46: coeff = 43'h6fde433c82c;
        7'd47: coeff = 43'h70b2e368834;
        7'd48: coeff = 43'h719381ce010;
        7'd49: coeff = 43'h720901de010;
        7'd50: coeff = 43'h728281ed814;
        7'd51: coeff = 43'h73006201014;
        7'd52: coeff = 43'h73834215818;
        7'd53: coeff = 43'h740ba22c81c;
        7'd54: coeff = 43'h749a4248020;
        7'd55: coeff = 43'h75304268024;
        7'd56: coeff = 43'h75cec14600c;
        7'd57: coeff = 43'h7621a15100c;
        7'd58: coeff = 43'h7677615d80c;
        7'd59: coeff = 43'h76d04169810;
        7'd60: coeff = 43'h772ca179010;
        7'd61: coeff = 43'h778ce189014;
        7'd62: coeff = 43'h77f1a19b818;
        7'd63: coeff = 43'h785ba1b201c;
        7'd64: coeff = 43'h78cb80e6808;
        7'd65: coeff = 43'h790620ee808;
        7'd66: coeff = 43'h7942c0f7008;
        7'd67: coeff = 43'h798180ff00c;
        7'd68: coeff = 43'h79c2c10a00c;
        7'd69: coeff = 43'h7a06e11700c;
        7'd70: coeff = 43'h7a4e0123810;
        7'd71: coeff = 43'h7a98e132814;
        7'd72: coeff = 43'h7ae800a3804;
        7'd73: coeff = 43'h7b1160a9804;
        7'd74: coeff = 43'h7b3c40ad808;
        7'd75: coeff = 43'h7b68a0b4808;
        7'd76: coeff = 43'h7b96c0bc808;
        7'd77: coeff = 43'h7bc6e0c5808;
        7'd78: coeff = 43'h7bf920cd80c;
        7'd79: coeff = 43'h7c2e00da00c;
        7'd80: coeff = 43'h7c660073004;
        7'd81: coeff = 43'h7c834077004;
        7'd82: coeff = 43'h7ca1807b804;
        7'd83: coeff = 43'h7cc0e080804;
        7'd84: coeff = 43'h7ce18086004;
        7'd85: coeff = 43'h7d03808a808;
        7'd86: coeff = 43'h7d272091808;
        7'd87: coeff = 43'h7d4c809a008;
        7'd88: coeff = 43'h7d742051004;
        7'd89: coeff = 43'h7d88c053804;
        7'd90: coeff = 43'h7d9e2056804;
        7'd91: coeff = 43'h7db4605a004;
        7'd92: coeff = 43'h7dcb605e004;
        7'd93: coeff = 43'h7de38062804;
        7'd94: coeff = 43'h7dfca068004;
        7'd95: coeff = 43'h7e17206c008;
        7'd96: coeff = 43'h7e330073008;
        7'd97: coeff = 43'h7e50c07c008;
        7'd98: coeff = 43'h7e70c08500c;
        7'd99: coeff = 43'h7e93a092010;
        7'd100: coeff = 43'h7eba00a2818;
        7'd101: coeff = 43'h7ee5c0bb028;
        7'd102: coeff = 43'h7f1980e005c;
        7'd103: coeff = 43'h7f5d0070438;
        default: coeff = 43'd0;
    endcase
end


// Evaluate and round the unsigned quadratic polynomial
assign coeff_a = coeff[42:25];
assign coeff_b = coeff[24:11];
assign coeff_c = coeff[10:0];
assign base_term = {coeff_a, 32'd0};
assign product_b = coeff_b * t_q;
assign term_b = {product_b, 16'd0};
assign product_c1 = coeff_c * t_q;
assign product_c2 = product_c1 * t_q;
assign polynomial = base_term + term_b + product_c2;
assign rounded_polynomial = polynomial + ROUND_BIAS;
assign z = rounded_polynomial[49:34];

endmodule
