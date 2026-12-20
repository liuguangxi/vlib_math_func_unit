//==============================================================================
// mfu_atan2_w8.v
//
// Combinational four quadrant inverse tangent approximation for parameter w = 8.
//==============================================================================


module mfu_atan2_w8 (
    input signed [7:0] y,   // input data, fixed-point format sfix(8,7)
    input signed [7:0] x,   // input data, fixed-point format sfix(8,7)
    output [7:0] z          // output data, fixed-point format ufix(8,7)
);

// Local constants
localparam signed [12:0] PI_ANGLE = 13'sd2048;
localparam signed [12:0] ROUND_BIAS = 13'sd8;


// Local signals
wire signed [8:0] x_adj;
wire signed [8:0] y_adj;
wire [6:0] mask;
reg signed [10:0] x0;
reg signed [10:0] y0;
wire signed [12:0] z0;
wire signed [11:0] x1;
wire signed [9:0] y1;
wire signed [12:0] z1;
wire signed [11:0] x2;
wire signed [9:0] y2;
wire signed [12:0] z2;
wire signed [11:0] x3;
wire signed [8:0] y3;
wire signed [12:0] z3;
wire signed [11:0] x4;
wire signed [7:0] y4;
wire signed [12:0] z4;
wire signed [11:0] x5;
wire signed [7:0] y5;
wire signed [12:0] z5;
wire signed [11:0] x6;
wire signed [6:0] y6;
wire signed [12:0] z6;
wire signed [5:0] y7;
wire signed [12:0] z7;
wire signed [12:0] z8;
wire signed [12:0] z_rounded;


// Initialize the vector and quadrant angle
assign x_adj = (x[7]) ? -x : x;
assign y_adj = (x[7]) ? -y : y;
assign mask = (x_adj[6:0] ^ x_adj[7:1]) | (y_adj[6:0] ^ y_adj[7:1]);

always @(*) begin
    casez (mask)
        7'b1??????: begin
            x0 = $signed({x_adj, 2'd0});
            y0 = $signed({y_adj, 2'd0});
        end
        7'b01?????: begin
            x0 = $signed({x_adj[7:0], 3'd0});
            y0 = $signed({y_adj[7:0], 3'd0});
        end
        7'b001????: begin
            x0 = $signed({x_adj[6:0], 4'd0});
            y0 = $signed({y_adj[6:0], 4'd0});
        end
        7'b0001???: begin
            x0 = $signed({x_adj[5:0], 5'd0});
            y0 = $signed({y_adj[5:0], 5'd0});
        end
        7'b00001??: begin
            x0 = $signed({x_adj[4:0], 6'd0});
            y0 = $signed({y_adj[4:0], 6'd0});
        end
        7'b000001?: begin
            x0 = $signed({x_adj[3:0], 7'd0});
            y0 = $signed({y_adj[3:0], 7'd0});
        end
        default: begin
            x0 = $signed({x_adj[2:0], 8'd0});
            y0 = $signed({y_adj[2:0], 8'd0});
        end
    endcase
end

assign z0 = (x[7]) ? PI_ANGLE : 13'sd0;


// CORDIC vectoring iterations
// Angle steps: [512, 302, 160, 81, 41, 20, 10, 5]
assign x1 = (y0[10]) ? (x0 - y0) : (x0 + y0);
assign y1 = (y0[10]) ? (y0 + x0) : (y0 - x0);
assign z1 = (y0[10]) ? 13'sd0 : 13'sd1024;

assign x2 = (y1[9]) ? (x1 - (y1 >>> 1)) : (x1 + (y1 >>> 1));
assign y2 = (y1[9]) ? (y1 + (x1 >>> 1)) : (y1 - (x1 >>> 1));
assign z2 = (y1[9]) ? 13'sd0 : 13'sd604;

assign x3 = (y2[9]) ? (x2 - (y2 >>> 2)) : (x2 + (y2 >>> 2));
assign y3 = (y2[9]) ? (y2 + (x2 >>> 2)) : (y2 - (x2 >>> 2));
assign z3 = (y2[9]) ? 13'sd0 : 13'sd320;

assign x4 = x3;
assign y4 = (y3[8]) ? (y3 + (x3 >>> 3)) : (y3 - (x3 >>> 3));
assign z4 = (y3[8]) ? 13'sd0 : 13'sd162;

assign x5 = x4;
assign y5 = (y4[7]) ? (y4 + (x4 >>> 4)) : (y4 - (x4 >>> 4));
assign z5 = (y4[7]) ? 13'sd0 : 13'sd82;

assign x6 = x5;
assign y6 = (y5[7]) ? (y5 + (x5 >>> 5)) : (y5 - (x5 >>> 5));
assign z6 = (y5[7]) ? 13'sd0 : 13'sd40;

assign y7 = (y6[6]) ? (y6 + (x6 >>> 6)) : (y6 - (x6 >>> 6));
assign z7 = (y6[6]) ? 13'sd0 : 13'sd20;

assign z8 = (y7[5]) ? 13'sd0 : 13'sd10;


// Round the angle and select the output bits modulo 2^8
assign z_rounded = -13'sd1131 + ROUND_BIAS
                 + z0 + z1 + z2 + z3 + z4 + z5 + z6 + z7 + z8;
assign z = (y == 8'sd0 && x == 8'sd0) ? 8'd0 : z_rounded[11:4];

endmodule
