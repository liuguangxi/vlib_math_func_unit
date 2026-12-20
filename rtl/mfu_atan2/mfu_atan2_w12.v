//==============================================================================
// mfu_atan2_w12.v
//
// Combinational four quadrant inverse tangent approximation for parameter w = 12.
//==============================================================================


module mfu_atan2_w12 (
    input signed [11:0] y,  // input data, fixed-point format sfix(12,11)
    input signed [11:0] x,  // input data, fixed-point format sfix(12,11)
    output [11:0] z         // output data, fixed-point format ufix(12,11)
);

// Local constants
localparam signed [16:0] PI_ANGLE = 17'sd32768;
localparam signed [16:0] ROUND_BIAS = 17'sd8;


// Local signals
wire signed [12:0] x_adj;
wire signed [12:0] y_adj;
wire [10:0] mask;
reg signed [15:0] x0;
reg signed [15:0] y0;
wire signed [16:0] z0;
wire signed [16:0] x1;
wire signed [14:0] y1;
wire signed [16:0] z1;
wire signed [16:0] x2;
wire signed [14:0] y2;
wire signed [16:0] z2;
wire signed [16:0] x3;
wire signed [13:0] y3;
wire signed [16:0] z3;
wire signed [16:0] x4;
wire signed [12:0] y4;
wire signed [16:0] z4;
wire signed [16:0] x5;
wire signed [12:0] y5;
wire signed [16:0] z5;
wire signed [16:0] x6;
wire signed [11:0] y6;
wire signed [16:0] z6;
wire signed [16:0] x7;
wire signed [10:0] y7;
wire signed [16:0] z7;
wire signed [16:0] x8;
wire signed [9:0] y8;
wire signed [16:0] z8;
wire signed [16:0] x9;
wire signed [8:0] y9;
wire signed [16:0] z9;
wire signed [16:0] x10;
wire signed [7:0] y10;
wire signed [16:0] z10;
wire signed [6:0] y11;
wire signed [16:0] z11;
wire signed [16:0] z12;
wire signed [16:0] z_rounded;


// Initialize the vector and quadrant angle
assign x_adj = (x[11]) ? -x : x;
assign y_adj = (x[11]) ? -y : y;
assign mask = (x_adj[10:0] ^ x_adj[11:1]) | (y_adj[10:0] ^ y_adj[11:1]);

always @(*) begin
    casez (mask)
        11'b1??????????: begin
            x0 = $signed({x_adj, 3'd0});
            y0 = $signed({y_adj, 3'd0});
        end
        11'b01?????????: begin
            x0 = $signed({x_adj[11:0], 4'd0});
            y0 = $signed({y_adj[11:0], 4'd0});
        end
        11'b001????????: begin
            x0 = $signed({x_adj[10:0], 5'd0});
            y0 = $signed({y_adj[10:0], 5'd0});
        end
        11'b0001???????: begin
            x0 = $signed({x_adj[9:0], 6'd0});
            y0 = $signed({y_adj[9:0], 6'd0});
        end
        11'b00001??????: begin
            x0 = $signed({x_adj[8:0], 7'd0});
            y0 = $signed({y_adj[8:0], 7'd0});
        end
        11'b000001?????: begin
            x0 = $signed({x_adj[7:0], 8'd0});
            y0 = $signed({y_adj[7:0], 8'd0});
        end
        11'b0000001????: begin
            x0 = $signed({x_adj[6:0], 9'd0});
            y0 = $signed({y_adj[6:0], 9'd0});
        end
        11'b00000001???: begin
            x0 = $signed({x_adj[5:0], 10'd0});
            y0 = $signed({y_adj[5:0], 10'd0});
        end
        11'b000000001??: begin
            x0 = $signed({x_adj[4:0], 11'd0});
            y0 = $signed({y_adj[4:0], 11'd0});
        end
        11'b0000000001?: begin
            x0 = $signed({x_adj[3:0], 12'd0});
            y0 = $signed({y_adj[3:0], 12'd0});
        end
        default: begin
            x0 = $signed({x_adj[2:0], 13'd0});
            y0 = $signed({y_adj[2:0], 13'd0});
        end
    endcase
end

assign z0 = (x[11]) ? PI_ANGLE : 17'sd0;


// CORDIC vectoring iterations
// Angle steps: [8192, 4836, 2555, 1297, 651, 326, 163, 81, 41, 20, 10, 5]
assign x1 = (y0[15]) ? (x0 - y0) : (x0 + y0);
assign y1 = (y0[15]) ? (y0 + x0) : (y0 - x0);
assign z1 = (y0[15]) ? 17'sd0 : 17'sd16384;

assign x2 = (y1[14]) ? (x1 - (y1 >>> 1)) : (x1 + (y1 >>> 1));
assign y2 = (y1[14]) ? (y1 + (x1 >>> 1)) : (y1 - (x1 >>> 1));
assign z2 = (y1[14]) ? 17'sd0 : 17'sd9672;

assign x3 = (y2[14]) ? (x2 - (y2 >>> 2)) : (x2 + (y2 >>> 2));
assign y3 = (y2[14]) ? (y2 + (x2 >>> 2)) : (y2 - (x2 >>> 2));
assign z3 = (y2[14]) ? 17'sd0 : 17'sd5110;

assign x4 = (y3[13]) ? (x3 - (y3 >>> 3)) : (x3 + (y3 >>> 3));
assign y4 = (y3[13]) ? (y3 + (x3 >>> 3)) : (y3 - (x3 >>> 3));
assign z4 = (y3[13]) ? 17'sd0 : 17'sd2594;

assign x5 = (y4[12]) ? (x4 - (y4 >>> 4)) : (x4 + (y4 >>> 4));
assign y5 = (y4[12]) ? (y4 + (x4 >>> 4)) : (y4 - (x4 >>> 4));
assign z5 = (y4[12]) ? 17'sd0 : 17'sd1302;

assign x6 = x5;
assign y6 = (y5[12]) ? (y5 + (x5 >>> 5)) : (y5 - (x5 >>> 5));
assign z6 = (y5[12]) ? 17'sd0 : 17'sd652;

assign x7 = x6;
assign y7 = (y6[11]) ? (y6 + (x6 >>> 6)) : (y6 - (x6 >>> 6));
assign z7 = (y6[11]) ? 17'sd0 : 17'sd326;

assign x8 = x7;
assign y8 = (y7[10]) ? (y7 + (x7 >>> 7)) : (y7 - (x7 >>> 7));
assign z8 = (y7[10]) ? 17'sd0 : 17'sd162;

assign x9 = x8;
assign y9 = (y8[9]) ? (y8 + (x8 >>> 8)) : (y8 - (x8 >>> 8));
assign z9 = (y8[9]) ? 17'sd0 : 17'sd82;

assign x10 = x9;
assign y10 = (y9[8]) ? (y9 + (x9 >>> 9)) : (y9 - (x9 >>> 9));
assign z10 = (y9[8]) ? 17'sd0 : 17'sd40;

assign y11 = (y10[7]) ? (y10 + (x10 >>> 10)) : (y10 - (x10 >>> 10));
assign z11 = (y10[7]) ? 17'sd0 : 17'sd20;

assign z12 = (y11[6]) ? 17'sd0 : 17'sd10;


// Round the angle and select the output bits modulo 2^12
assign z_rounded = -17'sd18177 + ROUND_BIAS
                 + z0 + z1 + z2 + z3 + z4 + z5 + z6 + z7 + z8 + z9 + z10 + z11 + z12;
assign z = (y == 12'sd0 && x == 12'sd0) ? 12'd0 : z_rounded[15:4];

endmodule
