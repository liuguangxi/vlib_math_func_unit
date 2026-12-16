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
localparam signed [12:0] ANGLE_STEP_0 = 13'sd512;
localparam signed [12:0] ANGLE_STEP_1 = 13'sd302;
localparam signed [12:0] ANGLE_STEP_2 = 13'sd160;
localparam signed [12:0] ANGLE_STEP_3 = 13'sd81;
localparam signed [12:0] ANGLE_STEP_4 = 13'sd41;
localparam signed [12:0] ANGLE_STEP_5 = 13'sd20;
localparam signed [12:0] ANGLE_STEP_6 = 13'sd10;
localparam signed [12:0] ANGLE_STEP_7 = 13'sd5;


// Local signals
wire signed [14:0] x_scale;
wire signed [14:0] y_scale;
wire signed [16:0] x_iter [7:0];
wire signed [16:0] y_iter [7:0];
wire signed [12:0] angle_iter [8:0];
wire [7:0] y_sgn;
wire signed [12:0] angle_rounded;


// Initialize the vector and quadrant angle
assign x_scale = $signed({x, 7'd0});
assign y_scale = $signed({y, 7'd0});
assign x_iter[0] = (x[7]) ? -x_scale : x_scale;
assign y_iter[0] = (x[7]) ? -y_scale : y_scale;
assign angle_iter[0] = (x[7]) ? PI_ANGLE : 13'sd0;
assign y_sgn[0] = y[7] ^ x[7];


// CORDIC vectoring iterations
assign x_iter[1] = (y_sgn[0]) ? (x_iter[0] - y_iter[0]) : (x_iter[0] + y_iter[0]);
assign y_iter[1] = (y_sgn[0]) ? (y_iter[0] + x_iter[0]) : (y_iter[0] - x_iter[0]);
assign angle_iter[1] = (y_sgn[0]) ? (angle_iter[0] - ANGLE_STEP_0) : (angle_iter[0] + ANGLE_STEP_0);
assign y_sgn[1] = y_iter[1][16];

assign x_iter[2] = (y_sgn[1]) ? (x_iter[1] - (y_iter[1] >>> 1)) : (x_iter[1] + (y_iter[1] >>> 1));
assign y_iter[2] = (y_sgn[1]) ? (y_iter[1] + (x_iter[1] >>> 1)) : (y_iter[1] - (x_iter[1] >>> 1));
assign angle_iter[2] = (y_sgn[1]) ? (angle_iter[1] - ANGLE_STEP_1) : (angle_iter[1] + ANGLE_STEP_1);
assign y_sgn[2] = y_iter[2][16];

assign x_iter[3] = (y_sgn[2]) ? (x_iter[2] - (y_iter[2] >>> 2)) : (x_iter[2] + (y_iter[2] >>> 2));
assign y_iter[3] = (y_sgn[2]) ? (y_iter[2] + (x_iter[2] >>> 2)) : (y_iter[2] - (x_iter[2] >>> 2));
assign angle_iter[3] = (y_sgn[2]) ? (angle_iter[2] - ANGLE_STEP_2) : (angle_iter[2] + ANGLE_STEP_2);
assign y_sgn[3] = y_iter[3][16];

assign x_iter[4] = (y_sgn[3]) ? (x_iter[3] - (y_iter[3] >>> 3)) : (x_iter[3] + (y_iter[3] >>> 3));
assign y_iter[4] = (y_sgn[3]) ? (y_iter[3] + (x_iter[3] >>> 3)) : (y_iter[3] - (x_iter[3] >>> 3));
assign angle_iter[4] = (y_sgn[3]) ? (angle_iter[3] - ANGLE_STEP_3) : (angle_iter[3] + ANGLE_STEP_3);
assign y_sgn[4] = y_iter[4][16];

assign x_iter[5] = (y_sgn[4]) ? (x_iter[4] - (y_iter[4] >>> 4)) : (x_iter[4] + (y_iter[4] >>> 4));
assign y_iter[5] = (y_sgn[4]) ? (y_iter[4] + (x_iter[4] >>> 4)) : (y_iter[4] - (x_iter[4] >>> 4));
assign angle_iter[5] = (y_sgn[4]) ? (angle_iter[4] - ANGLE_STEP_4) : (angle_iter[4] + ANGLE_STEP_4);
assign y_sgn[5] = y_iter[5][16];

assign x_iter[6] = (y_sgn[5]) ? (x_iter[5] - (y_iter[5] >>> 5)) : (x_iter[5] + (y_iter[5] >>> 5));
assign y_iter[6] = (y_sgn[5]) ? (y_iter[5] + (x_iter[5] >>> 5)) : (y_iter[5] - (x_iter[5] >>> 5));
assign angle_iter[6] = (y_sgn[5]) ? (angle_iter[5] - ANGLE_STEP_5) : (angle_iter[5] + ANGLE_STEP_5);
assign y_sgn[6] = y_iter[6][16];

assign x_iter[7] = (y_sgn[6]) ? (x_iter[6] - (y_iter[6] >>> 6)) : (x_iter[6] + (y_iter[6] >>> 6));
assign y_iter[7] = (y_sgn[6]) ? (y_iter[6] + (x_iter[6] >>> 6)) : (y_iter[6] - (x_iter[6] >>> 6));
assign angle_iter[7] = (y_sgn[6]) ? (angle_iter[6] - ANGLE_STEP_6) : (angle_iter[6] + ANGLE_STEP_6);
assign y_sgn[7] = y_iter[7][16];

assign angle_iter[8] = (y_sgn[7]) ? (angle_iter[7] - ANGLE_STEP_7) : (angle_iter[7] + ANGLE_STEP_7);


// Round the angle and select the output bits modulo 2^8
assign angle_rounded = angle_iter[8] + ROUND_BIAS;
assign z = (y == 8'sd0 && x == 8'sd0) ? 8'd0 : angle_rounded[11:4];

endmodule
