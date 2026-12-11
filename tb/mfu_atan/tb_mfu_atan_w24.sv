//==============================================================================
// tb_mfu_atan_w24.sv
//
// Testbench for module mfu_atan_w24.
//==============================================================================


`timescale 1 ns / 1 ps


module tb_mfu_atan_w24;

// Constants
localparam int Width = 24;
localparam real Pi = 3.14159265358979323846;
localparam int unsigned MinInput = 0;
localparam int unsigned MaxInput = (1 << Width) - 1;
localparam real MaxErrorUlp = 1.0;


// Global variables
int unsigned num_test;
int unsigned num_fail;


// Signals
logic [Width-1:0] a;
logic [Width-1:0] z;


// Instances
mfu_atan_w24 dut (
    .a  (a),
    .z  (z)
);


// Exhaustively compare all legal inputs against the ideal logarithm
task automatic check_error_range;
    real ideal_ulp;
    real error_ulp;
    real worse_error;
    int unsigned worst_input;

    a = 'd0;
    num_test = 0;
    num_fail = 0;
    worse_error = 0.0;
    worst_input = 0;

    for (int unsigned value = MinInput; value <= MaxInput; value++) begin
        a = value[Width-1:0];
        #1;
        ideal_ulp = $atan(value / 16777216.0) / Pi * 67108864.0;
        error_ulp = z - ideal_ulp;
        if (error_ulp < 0.0) error_ulp = -error_ulp;

        num_test++;
        if (error_ulp > worse_error) begin
            worse_error = error_ulp;
            worst_input = value;
        end

        if (error_ulp > MaxErrorUlp) begin
            $display("FAIL: a = %0d, z = %0d, ideal = %0.8f, ulp error = %0.8f ulp",
                     value, z, ideal_ulp, error_ulp);
            num_fail++;
        end
    end

    if (num_fail == 0)
        $display("PASS (Total %0d, max abs error %0.8f ulp at a = %0d)",
                 num_test, worse_error, worst_input);
    else
        $display("FAIL (Total %0d / Fail %0d, max abs error %0.8f ulp at a = %0d)",
                 num_test, num_fail, worse_error, worst_input);
endtask


// Main process
initial begin
    check_error_range;

    $finish;
end

endmodule
