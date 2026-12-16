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
localparam signed [16:0] ANGLE_STEP_0 = 17'sd8192;
localparam signed [16:0] ANGLE_STEP_1 = 17'sd4836;
localparam signed [16:0] ANGLE_STEP_2 = 17'sd2555;
localparam signed [16:0] ANGLE_STEP_3 = 17'sd1297;
localparam signed [16:0] ANGLE_STEP_4 = 17'sd651;
localparam signed [16:0] ANGLE_STEP_5 = 17'sd326;
localparam signed [16:0] ANGLE_STEP_6 = 17'sd163;
localparam signed [16:0] ANGLE_STEP_7 = 17'sd81;
localparam signed [16:0] ANGLE_STEP_8 = 17'sd41;
localparam signed [16:0] ANGLE_STEP_9 = 17'sd20;
localparam signed [16:0] ANGLE_STEP_10 = 17'sd10;
localparam signed [16:0] ANGLE_STEP_11 = 17'sd5;


// Local signals
wire signed [22:0] x_scale;
wire signed [22:0] y_scale;
wire signed [24:0] x_iter [11:0];
wire signed [24:0] y_iter [11:0];
wire signed [16:0] angle_iter [12:0];
wire [11:0] y_sgn;
wire signed [16:0] angle_rounded;


// Initialize the vector and quadrant angle
assign x_scale = $signed({x, 11'd0});
assign y_scale = $signed({y, 11'd0});
assign x_iter[0] = (x[11]) ? -x_scale : x_scale;
assign y_iter[0] = (x[11]) ? -y_scale : y_scale;
assign angle_iter[0] = (x[11]) ? PI_ANGLE : 17'sd0;
assign y_sgn[0] = y[11] ^ x[11];


// CORDIC vectoring iterations
assign x_iter[1] = (y_sgn[0]) ? (x_iter[0] - y_iter[0]) : (x_iter[0] + y_iter[0]);
assign y_iter[1] = (y_sgn[0]) ? (y_iter[0] + x_iter[0]) : (y_iter[0] - x_iter[0]);
assign angle_iter[1] = (y_sgn[0]) ? (angle_iter[0] - ANGLE_STEP_0) : (angle_iter[0] + ANGLE_STEP_0);
assign y_sgn[1] = y_iter[1][24];

assign x_iter[2] = (y_sgn[1]) ? (x_iter[1] - (y_iter[1] >>> 1)) : (x_iter[1] + (y_iter[1] >>> 1));
assign y_iter[2] = (y_sgn[1]) ? (y_iter[1] + (x_iter[1] >>> 1)) : (y_iter[1] - (x_iter[1] >>> 1));
assign angle_iter[2] = (y_sgn[1]) ? (angle_iter[1] - ANGLE_STEP_1) : (angle_iter[1] + ANGLE_STEP_1);
assign y_sgn[2] = y_iter[2][24];

assign x_iter[3] = (y_sgn[2]) ? (x_iter[2] - (y_iter[2] >>> 2)) : (x_iter[2] + (y_iter[2] >>> 2));
assign y_iter[3] = (y_sgn[2]) ? (y_iter[2] + (x_iter[2] >>> 2)) : (y_iter[2] - (x_iter[2] >>> 2));
assign angle_iter[3] = (y_sgn[2]) ? (angle_iter[2] - ANGLE_STEP_2) : (angle_iter[2] + ANGLE_STEP_2);
assign y_sgn[3] = y_iter[3][24];

assign x_iter[4] = (y_sgn[3]) ? (x_iter[3] - (y_iter[3] >>> 3)) : (x_iter[3] + (y_iter[3] >>> 3));
assign y_iter[4] = (y_sgn[3]) ? (y_iter[3] + (x_iter[3] >>> 3)) : (y_iter[3] - (x_iter[3] >>> 3));
assign angle_iter[4] = (y_sgn[3]) ? (angle_iter[3] - ANGLE_STEP_3) : (angle_iter[3] + ANGLE_STEP_3);
assign y_sgn[4] = y_iter[4][24];

assign x_iter[5] = (y_sgn[4]) ? (x_iter[4] - (y_iter[4] >>> 4)) : (x_iter[4] + (y_iter[4] >>> 4));
assign y_iter[5] = (y_sgn[4]) ? (y_iter[4] + (x_iter[4] >>> 4)) : (y_iter[4] - (x_iter[4] >>> 4));
assign angle_iter[5] = (y_sgn[4]) ? (angle_iter[4] - ANGLE_STEP_4) : (angle_iter[4] + ANGLE_STEP_4);
assign y_sgn[5] = y_iter[5][24];

assign x_iter[6] = (y_sgn[5]) ? (x_iter[5] - (y_iter[5] >>> 5)) : (x_iter[5] + (y_iter[5] >>> 5));
assign y_iter[6] = (y_sgn[5]) ? (y_iter[5] + (x_iter[5] >>> 5)) : (y_iter[5] - (x_iter[5] >>> 5));
assign angle_iter[6] = (y_sgn[5]) ? (angle_iter[5] - ANGLE_STEP_5) : (angle_iter[5] + ANGLE_STEP_5);
assign y_sgn[6] = y_iter[6][24];

assign x_iter[7] = (y_sgn[6]) ? (x_iter[6] - (y_iter[6] >>> 6)) : (x_iter[6] + (y_iter[6] >>> 6));
assign y_iter[7] = (y_sgn[6]) ? (y_iter[6] + (x_iter[6] >>> 6)) : (y_iter[6] - (x_iter[6] >>> 6));
assign angle_iter[7] = (y_sgn[6]) ? (angle_iter[6] - ANGLE_STEP_6) : (angle_iter[6] + ANGLE_STEP_6);
assign y_sgn[7] = y_iter[7][24];

assign x_iter[8] = (y_sgn[7]) ? (x_iter[7] - (y_iter[7] >>> 7)) : (x_iter[7] + (y_iter[7] >>> 7));
assign y_iter[8] = (y_sgn[7]) ? (y_iter[7] + (x_iter[7] >>> 7)) : (y_iter[7] - (x_iter[7] >>> 7));
assign angle_iter[8] = (y_sgn[7]) ? (angle_iter[7] - ANGLE_STEP_7) : (angle_iter[7] + ANGLE_STEP_7);
assign y_sgn[8] = y_iter[8][24];

assign x_iter[9] = (y_sgn[8]) ? (x_iter[8] - (y_iter[8] >>> 8)) : (x_iter[8] + (y_iter[8] >>> 8));
assign y_iter[9] = (y_sgn[8]) ? (y_iter[8] + (x_iter[8] >>> 8)) : (y_iter[8] - (x_iter[8] >>> 8));
assign angle_iter[9] = (y_sgn[8]) ? (angle_iter[8] - ANGLE_STEP_8) : (angle_iter[8] + ANGLE_STEP_8);
assign y_sgn[9] = y_iter[9][24];

assign x_iter[10] = (y_sgn[9]) ? (x_iter[9] - (y_iter[9] >>> 9)) : (x_iter[9] + (y_iter[9] >>> 9));
assign y_iter[10] = (y_sgn[9]) ? (y_iter[9] + (x_iter[9] >>> 9)) : (y_iter[9] - (x_iter[9] >>> 9));
assign angle_iter[10] = (y_sgn[9]) ? (angle_iter[9] - ANGLE_STEP_9) : (angle_iter[9] + ANGLE_STEP_9);
assign y_sgn[10] = y_iter[10][24];

assign x_iter[11] = (y_sgn[10]) ? (x_iter[10] - (y_iter[10] >>> 10)) : (x_iter[10] + (y_iter[10] >>> 10));
assign y_iter[11] = (y_sgn[10]) ? (y_iter[10] + (x_iter[10] >>> 10)) : (y_iter[10] - (x_iter[10] >>> 10));
assign angle_iter[11] = (y_sgn[10]) ? (angle_iter[10] - ANGLE_STEP_10) : (angle_iter[10] + ANGLE_STEP_10);
assign y_sgn[11] = y_iter[11][24];

assign angle_iter[12] = (y_sgn[11]) ? (angle_iter[11] - ANGLE_STEP_11) : (angle_iter[11] + ANGLE_STEP_11);


// Round the angle and select the output bits modulo 2^12
assign angle_rounded = angle_iter[12] + ROUND_BIAS;
assign z = (y == 12'sd0 && x == 12'sd0) ? 12'd0 : angle_rounded[15:4];

endmodule
