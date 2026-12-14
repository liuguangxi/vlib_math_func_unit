//==============================================================================
// mfu_atanh_w16.v
//
// Combinational inverse hyperbolic tangent approximation for parameter w = 16.
//==============================================================================


module mfu_atanh_w16 (
    input [15:0] a,     // input data, fixed-point format ufix(16,16)
    output [15:0] z     // output data, fixed-point format ufix(16,13)
);

// Local constants
localparam [49:0] ROUND_BIAS = 50'd8589934592;


// Local signals/variables
reg [6:0] segment;
reg [15:0] t_q;
reg [39:0] coeff;
wire [17:0] coeff_a;
wire [14:0] coeff_b;
wire [6:0] coeff_c;
wire [30:0] product_b;
wire [46:0] term_b;
wire [22:0] product_c1;
wire [38:0] product_c2;
wire [49:0] base_term;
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
            t_q = {a[0:0], 15'd0};
        end
        16'b111111111111????: begin
            segment = {4'd12, a[3:1]};
            t_q = {a[0:0], 15'd0};
        end
        default: begin
            segment = 7'd0;
            t_q = 16'd0;
        end
    endcase
end


// Read the fixed-point quadratic coefficients for the selected segment
always @(*) begin
    case (segment)
        7'd0: coeff = 40'h000003ff04;
        7'd1: coeff = 40'h0200c4030c;
        7'd2: coeff = 40'h0405840f95;
        7'd3: coeff = 40'h061284249f;
        7'd4: coeff = 40'h082c44432b;
        7'd5: coeff = 40'h0a58c46db9;
        7'd6: coeff = 40'h0c9d84a5cb;
        7'd7: coeff = 40'h0f0344f063;
        7'd8: coeff = 40'h119402aa1f;
        7'd9: coeff = 40'h12f0c2c924;
        7'd10: coeff = 40'h145e02ecaa;
        7'd11: coeff = 40'h15dec31631;
        7'd12: coeff = 40'h177643473b;
        7'd13: coeff = 40'h1928838248;
        7'd14: coeff = 40'h1afb83c958;
        7'd15: coeff = 40'h1cf64420ef;
        7'd16: coeff = 40'h1f228248a1;
        7'd17: coeff = 40'h204f426a26;
        7'd18: coeff = 40'h218e0290ac;
        7'd19: coeff = 40'h22e142bcb4;
        7'd20: coeff = 40'h244c82f0bd;
        7'd21: coeff = 40'h25d4032dca;
        7'd22: coeff = 40'h277d83775a;
        7'd23: coeff = 40'h294f83d0f1;
        7'd24: coeff = 40'h2b544221a2;
        7'd25: coeff = 40'h2c6d8243a7;
        7'd26: coeff = 40'h2d99426aad;
        7'd27: coeff = 40'h2ed9829734;
        7'd28: coeff = 40'h303242cbbe;
        7'd29: coeff = 40'h31a783094a;
        7'd30: coeff = 40'h333e83535b;
        7'd31: coeff = 40'h34fec3ad71;
        7'd32: coeff = 40'h36f1821022;
        7'd33: coeff = 40'h3802423227;
        7'd34: coeff = 40'h392502592d;
        7'd35: coeff = 40'h3a5cc28634;
        7'd36: coeff = 40'h3bad02ba3e;
        7'd37: coeff = 40'h3d1982f84a;
        7'd38: coeff = 40'h3ea803425b;
        7'd39: coeff = 40'h405fc39c72;
        7'd40: coeff = 40'h424a4207a2;
        7'd41: coeff = 40'h4356c22a27;
        7'd42: coeff = 40'h44754250ad;
        7'd43: coeff = 40'h45a9027db4;
        7'd44: coeff = 40'h46f4c2b23e;
        7'd45: coeff = 40'h485d42efca;
        7'd46: coeff = 40'h49e7c339db;
        7'd47: coeff = 40'h4b9b839472;
        7'd48: coeff = 40'h4d81c203a2;
        7'd49: coeff = 40'h4e8c4225a7;
        7'd50: coeff = 40'h4fa8c24cad;
        7'd51: coeff = 40'h50da4279b4;
        7'd52: coeff = 40'h522442adbe;
        7'd53: coeff = 40'h538ac2ebca;
        7'd54: coeff = 40'h55130335db;
        7'd55: coeff = 40'h56c4c39071;
        7'd56: coeff = 40'h58a90201a2;
        7'd57: coeff = 40'h59b28223a7;
        7'd58: coeff = 40'h5ace024aad;
        7'd59: coeff = 40'h5bfe8277b4;
        7'd60: coeff = 40'h5d4782abbe;
        7'd61: coeff = 40'h5eacc2e9ca;
        7'd62: coeff = 40'h60344333db;
        7'd63: coeff = 40'h61e4c38e71;
        7'd64: coeff = 40'h63c84200a2;
        7'd65: coeff = 40'h64d10222a7;
        7'd66: coeff = 40'h65ec4249ad;
        7'd67: coeff = 40'h671c4276b4;
        7'd68: coeff = 40'h686482ab3e;
        7'd69: coeff = 40'h69c982e8ca;
        7'd70: coeff = 40'h6b504332da;
        7'd71: coeff = 40'h6d00838d71;
        7'd72: coeff = 40'h6ee3420022;
        7'd73: coeff = 40'h6fec0222a7;
        7'd74: coeff = 40'h7106c2492d;
        7'd75: coeff = 40'h7236827634;
        7'd76: coeff = 40'h737ec2aabd;
        7'd77: coeff = 40'h74e342e84a;
        7'd78: coeff = 40'h766a0332da;
        7'd79: coeff = 40'h7819c38d70;
        7'd80: coeff = 40'h79fc820022;
        7'd81: coeff = 40'h7b05022226;
        7'd82: coeff = 40'h7c1fc2492c;
        7'd83: coeff = 40'h7d4f427633;
        7'd84: coeff = 40'h7e9742aabd;
        7'd85: coeff = 40'h7ffbc2e8c9;
        7'd86: coeff = 40'h81824332d9;
        7'd87: coeff = 40'h8332038d6e;
        7'd88: coeff = 40'h8514820880;
        7'd89: coeff = 40'h861d022b80;
        7'd90: coeff = 40'h8737c25400;
        7'd91: coeff = 40'h8867428280;
        7'd92: coeff = 40'h89af42b980;
        7'd93: coeff = 40'h8b13c2fa80;
        7'd94: coeff = 40'h8c9a034880;
        7'd95: coeff = 40'h8e49c3a880;
        7'd96: coeff = 40'h902c442180;
        7'd97: coeff = 40'h924f44be80;
        7'd98: coeff = 40'h94c6c59180;
        7'd99: coeff = 40'h97b186be80;
        7'd100: coeff = 40'h9b43888c00;
        7'd101: coeff = 40'h9fde0bab80;
        7'd102: coeff = 40'ha65ad26980;
        7'd103: coeff = 40'hb1722c5c80;
        default: coeff = 40'd0;
    endcase
end


// Evaluate and round the unsigned quadratic polynomial
assign coeff_a = coeff[39:22];
assign coeff_b = coeff[21:7];
assign coeff_c = coeff[6:0];
assign base_term = {coeff_a, 32'd0};
assign product_b = coeff_b * t_q;
assign term_b = {product_b, 16'd0};
assign product_c1 = coeff_c * t_q;
assign product_c2 = product_c1 * t_q;
assign polynomial = base_term + term_b + product_c2;
assign rounded_polynomial = polynomial + ROUND_BIAS;
assign z = rounded_polynomial[49:34];

endmodule
