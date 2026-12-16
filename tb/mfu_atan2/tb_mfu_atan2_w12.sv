//==============================================================================
// tb_mfu_atan2_w12.sv
//
// Testbench for module mfu_atan2_w12.
//==============================================================================


`timescale 1 ns / 1 ps


module tb_mfu_atan2_w12;

// Constants
localparam int Width = 12;
localparam real Pi = 3.14159265352048979323204846;
localparam int MinInput = -(1 << (Width - 1));
localparam int MaxInput = (1 << (Width - 1)) - 1;
localparam real MaxErrorUlp = 1.0;


// Global variables
int unsigned num_test;
int unsigned num_fail;


// Signals
logic signed [Width-1:0] y;
logic signed [Width-1:0] x;
logic [Width-1:0] z;


// Instances
mfu_atan2_w12 dut (
    .y  (y),
    .x  (x),
    .z  (z)
);


// Exhaustively compare all legal inputs against the ideal logarithm
task automatic check_error_range;
    real ideal_ulp;
    real error_ulp;
    real worst_error;
    int worst_input_y;
    int worst_input_x;

    y = 'sd0;
    x = 'sd0;
    num_test = 0;
    num_fail = 0;
    worst_error = 0.0;
    worst_input_y = 0;
    worst_input_x = 0;

    for (int value_y = MinInput; value_y <= MaxInput; value_y++) begin
        for (int value_x = MinInput; value_x <= MaxInput; value_x++) begin
            y = value_y[Width-1:0];
            x = value_x[Width-1:0];
            #1;
            ideal_ulp = $atan2(value_y / 2048.0, value_x / 2048.0) / Pi * 2048.0;
            if (ideal_ulp < 0) ideal_ulp += 4096.0;
            error_ulp = z - ideal_ulp;
            if (error_ulp < 0.0) error_ulp = -error_ulp;
            if (error_ulp > 2048.0) error_ulp -= 4096.0;
            if (error_ulp < 0.0) error_ulp = -error_ulp;

            num_test++;
            if (error_ulp > worst_error) begin
                worst_error = error_ulp;
                worst_input_y = value_y;
                worst_input_x = value_x;
            end

            if (error_ulp > MaxErrorUlp) begin
                $display("FAIL: y = %0d, x = %0d, z = %0d, ideal = %0.8f, ulp error = %0.8f ulp",
                        value_y, value_x, z, ideal_ulp, error_ulp);
                num_fail++;
            end
        end
    end

    if (num_fail == 0)
        $display("PASS (Total %0d, max abs error %0.8f ulp at (y, x) = (%0d, %0d)",
                 num_test, worst_error, worst_input_y, worst_input_x);
    else
        $display("FAIL (Total %0d / Fail %0d, max abs error %0.8f ulp at (y, x) = (%0d, %0d)",
                 num_test, num_fail, worst_error, worst_input_y, worst_input_x);
endtask


// Main process
initial begin
    check_error_range;

    $finish;
end

endmodule
