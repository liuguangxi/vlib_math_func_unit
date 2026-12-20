//==============================================================================
// mfu_atan2_w16.v
//
// Combinational four quadrant inverse tangent approximation for parameter w = 16.
//==============================================================================


module mfu_atan2_w16 (
    input signed [15:0] y,  // input data, fixed-point format sfix(16,15)
    input signed [15:0] x,  // input data, fixed-point format sfix(16,15)
    output [15:0] z         // output data, fixed-point format ufix(16,15)
);

// Local constants
localparam signed [21:0] PI_ANGLE = 22'sd1048576;
localparam signed [21:0] ROUND_BIAS = 22'sd16;


// Local signals
wire signed [16:0] x_adj;
wire signed [16:0] y_adj;
wire [14:0] mask;
reg signed [20:0] x0;
reg signed [20:0] y0;
wire signed [21:0] z0;
wire signed [21:0] x1;
wire signed [19:0] y1;
wire signed [21:0] z1;
wire signed [21:0] x2;
wire signed [19:0] y2;
wire signed [21:0] z2;
wire signed [21:0] x3;
wire signed [18:0] y3;
wire signed [21:0] z3;
wire signed [21:0] x4;
wire signed [17:0] y4;
wire signed [21:0] z4;
wire signed [21:0] x5;
wire signed [17:0] y5;
wire signed [21:0] z5;
wire signed [21:0] x6;
wire signed [16:0] y6;
wire signed [21:0] z6;
wire signed [21:0] x7;
wire signed [15:0] y7;
wire signed [21:0] z7;
wire signed [21:0] x8;
wire signed [14:0] y8;
wire signed [21:0] z8;
wire signed [21:0] x9;
wire signed [13:0] y9;
wire signed [21:0] z9;
wire signed [21:0] x10;
wire signed [12:0] y10;
wire signed [21:0] z10;
wire signed [21:0] x11;
wire signed [11:0] y11;
wire signed [21:0] z11;
wire signed [21:0] x12;
wire signed [10:0] y12;
wire signed [21:0] z12;
wire signed [21:0] x13;
wire signed [9:0] y13;
wire signed [21:0] z13;
wire signed [21:0] x14;
wire signed [8:0] y14;
wire signed [21:0] z14;
wire signed [7:0] y15;
wire signed [21:0] z15;
wire signed [21:0] z16;
wire signed [21:0] z_rounded;


// Initialize the vector and quadrant angle
assign x_adj = (x[15]) ? -x : x;
assign y_adj = (x[15]) ? -y : y;
assign mask = (x_adj[14:0] ^ x_adj[15:1]) | (y_adj[14:0] ^ y_adj[15:1]);

always @(*) begin
    casez (mask)
        15'b1??????????????: begin
            x0 = $signed({x_adj, 4'd0});
            y0 = $signed({y_adj, 4'd0});
        end
        15'b01?????????????: begin
            x0 = $signed({x_adj[15:0], 5'd0});
            y0 = $signed({y_adj[15:0], 5'd0});
        end
        15'b001????????????: begin
            x0 = $signed({x_adj[14:0], 6'd0});
            y0 = $signed({y_adj[14:0], 6'd0});
        end
        15'b0001???????????: begin
            x0 = $signed({x_adj[13:0], 7'd0});
            y0 = $signed({y_adj[13:0], 7'd0});
        end
        15'b00001??????????: begin
            x0 = $signed({x_adj[12:0], 8'd0});
            y0 = $signed({y_adj[12:0], 8'd0});
        end
        15'b000001?????????: begin
            x0 = $signed({x_adj[11:0], 9'd0});
            y0 = $signed({y_adj[11:0], 9'd0});
        end
        15'b0000001????????: begin
            x0 = $signed({x_adj[10:0], 10'd0});
            y0 = $signed({y_adj[10:0], 10'd0});
        end
        15'b00000001???????: begin
            x0 = $signed({x_adj[9:0], 11'd0});
            y0 = $signed({y_adj[9:0], 11'd0});
        end
        15'b000000001??????: begin
            x0 = $signed({x_adj[8:0], 12'd0});
            y0 = $signed({y_adj[8:0], 12'd0});
        end
        15'b0000000001?????: begin
            x0 = $signed({x_adj[7:0], 13'd0});
            y0 = $signed({y_adj[7:0], 13'd0});
        end
        15'b00000000001????: begin
            x0 = $signed({x_adj[6:0], 14'd0});
            y0 = $signed({y_adj[6:0], 14'd0});
        end
        15'b000000000001???: begin
            x0 = $signed({x_adj[5:0], 15'd0});
            y0 = $signed({y_adj[5:0], 15'd0});
        end
        15'b0000000000001??: begin
            x0 = $signed({x_adj[4:0], 16'd0});
            y0 = $signed({y_adj[4:0], 16'd0});
        end
        15'b00000000000001?: begin
            x0 = $signed({x_adj[3:0], 17'd0});
            y0 = $signed({y_adj[3:0], 17'd0});
        end
        default: begin
            x0 = $signed({x_adj[2:0], 18'd0});
            y0 = $signed({y_adj[2:0], 18'd0});
        end
    endcase
end

assign z0 = (x[15]) ? PI_ANGLE : 22'sd0;


// CORDIC vectoring iterations
// Angle steps: [
//   262144, 154753, 81767, 41506, 20834, 10427, 5215, 2608,
//   1304, 652, 326, 163, 81, 41, 20, 10
// ]
assign x1 = (y0[20]) ? (x0 - y0) : (x0 + y0);
assign y1 = (y0[20]) ? (y0 + x0) : (y0 - x0);
assign z1 = (y0[20]) ? 22'sd0 : 22'sd524288;

assign x2 = (y1[19]) ? (x1 - (y1 >>> 1)) : (x1 + (y1 >>> 1));
assign y2 = (y1[19]) ? (y1 + (x1 >>> 1)) : (y1 - (x1 >>> 1));
assign z2 = (y1[19]) ? 22'sd0 : 22'sd309506;

assign x3 = (y2[19]) ? (x2 - (y2 >>> 2)) : (x2 + (y2 >>> 2));
assign y3 = (y2[19]) ? (y2 + (x2 >>> 2)) : (y2 - (x2 >>> 2));
assign z3 = (y2[19]) ? 22'sd0 : 22'sd163534;

assign x4 = (y3[18]) ? (x3 - (y3 >>> 3)) : (x3 + (y3 >>> 3));
assign y4 = (y3[18]) ? (y3 + (x3 >>> 3)) : (y3 - (x3 >>> 3));
assign z4 = (y3[18]) ? 22'sd0 : 22'sd83012;

assign x5 = (y4[17]) ? (x4 - (y4 >>> 4)) : (x4 + (y4 >>> 4));
assign y5 = (y4[17]) ? (y4 + (x4 >>> 4)) : (y4 - (x4 >>> 4));
assign z5 = (y4[17]) ? 22'sd0 : 22'sd41668;

assign x6 = (y5[17]) ? (x5 - (y5 >>> 5)) : (x5 + (y5 >>> 5));
assign y6 = (y5[17]) ? (y5 + (x5 >>> 5)) : (y5 - (x5 >>> 5));
assign z6 = (y5[17]) ? 22'sd0 : 22'sd20854;

assign x7 = (y6[16]) ? (x6 - (y6 >>> 6)) : (x6 + (y6 >>> 6));
assign y7 = (y6[16]) ? (y6 + (x6 >>> 6)) : (y6 - (x6 >>> 6));
assign z7 = (y6[16]) ? 22'sd0 : 22'sd10430;

assign x8 = x7;
assign y8 = (y7[15]) ? (y7 + (x7 >>> 7)) : (y7 - (x7 >>> 7));
assign z8 = (y7[15]) ? 22'sd0 : 22'sd5216;

assign x9 = x8;
assign y9 = (y8[14]) ? (y8 + (x8 >>> 8)) : (y8 - (x8 >>> 8));
assign z9 = (y8[14]) ? 22'sd0 : 22'sd2608;

assign x10 = x9;
assign y10 = (y9[13]) ? (y9 + (x9 >>> 9)) : (y9 - (x9 >>> 9));
assign z10 = (y9[13]) ? 22'sd0 : 22'sd1304;

assign x11 = x10;
assign y11 = (y10[12]) ? (y10 + (x10 >>> 10)) : (y10 - (x10 >>> 10));
assign z11 = (y10[12]) ? 22'sd0 : 22'sd652;

assign x12 = x11;
assign y12 = (y11[11]) ? (y11 + (x11 >>> 11)) : (y11 - (x11 >>> 11));
assign z12 = (y11[11]) ? 22'sd0 : 22'sd326;

assign x13 = x12;
assign y13 = (y12[10]) ? (y12 + (x12 >>> 12)) : (y12 - (x12 >>> 12));
assign z13 = (y12[10]) ? 22'sd0 : 22'sd162;

assign x14 = x13;
assign y14 = (y13[9]) ? (y13 + (x13 >>> 13)) : (y13 - (x13 >>> 13));
assign z14 = (y13[9]) ? 22'sd0 : 22'sd82;

assign y15 = (y14[8]) ? (y14 + (x14 >>> 14)) : (y14 - (x14 >>> 14));
assign z15 = (y14[8]) ? 22'sd0 : 22'sd40;

assign z16 = (y15[7]) ? 22'sd0 : 22'sd20;


// Round the angle and select the output bits modulo 2^12
assign z_rounded = -22'sd581851 + ROUND_BIAS
                 + z0 + z1 + z2 + z3 + z4 + z5 + z6 + z7 + z8
                 + z9 + z10 + z11 + z12 + z13 + z14 + z15 + z16;
assign z = (y == 16'sd0 && x == 16'sd0) ? 16'd0 : z_rounded[20:5];

endmodule
