//==============================================================================
// tb_mfu_atan2_w16.sv
//
// Testbench for module mfu_atan2_w16.
//==============================================================================


`timescale 1 ns / 1 ps


module tb_mfu_atan2_w16;

// Constants
localparam int Width = 16;
localparam real Pi = 3.14159265352048979323204846;
localparam int MinInput = -(1 << (Width - 1));
localparam int MaxInput = (1 << (Width - 1)) - 1;
localparam int Nrand = 1000000;
localparam real MaxErrorUlp = 1.0;


// Global variables
int unsigned num_test;
int unsigned num_fail;


// Signals
logic signed [Width-1:0] y;
logic signed [Width-1:0] x;
logic [Width-1:0] z;


// Instances
mfu_atan2_w16 dut (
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
    int values[388];
    int n;
    int value_y;
    int value_x;

    y = 'sd0;
    x = 'sd0;
    num_test = 0;
    num_fail = 0;
    worst_error = 0.0;
    worst_input_y = 0;
    worst_input_x = 0;

    values[0] = -17905;
    values[1] = -1376;
    values[2] = 1376;
    values[3] = 17905;
    n = 4;
    for (int value = MinInput; value < -32640; value++) begin
        values[n] = value;
        n++;
    end
    for (int value = -64; value < 64; value++) begin
        values[n] = value;
        n++;
    end
    for (int value = 32640; value <= MaxInput; value++) begin
        values[n] = value;
        n++;
    end
    for (int iy = 0; iy < 388; iy++) begin
        for (int ix = 0; ix < 388; ix++) begin
            value_y = values[iy];
            value_x = values[ix];
            y = value_y[Width-1:0];
            x = value_x[Width-1:0];
            #1;
            ideal_ulp = $atan2(value_y / 32768.0, value_x / 32768.0) / Pi * 32768.0;
            if (ideal_ulp < 0) ideal_ulp += 65536.0;
            error_ulp = z - ideal_ulp;
            if (error_ulp < 0.0) error_ulp = -error_ulp;
            if (error_ulp > 32768.0) error_ulp -= 65536.0;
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

    repeat (Nrand) begin
        assert(std::randomize(y));
        assert(std::randomize(x));
        #1;
        ideal_ulp = $atan2(y / 32768.0, x / 32768.0) / Pi * 32768.0;
        if (ideal_ulp < 0) ideal_ulp += 65536.0;
        error_ulp = z - ideal_ulp;
        if (error_ulp < 0.0) error_ulp = -error_ulp;
        if (error_ulp > 32768.0) error_ulp -= 65536.0;
        if (error_ulp < 0.0) error_ulp = -error_ulp;

        num_test++;
        if (error_ulp > worst_error) begin
            worst_error = error_ulp;
            worst_input_y = y;
            worst_input_x = x;
        end

        if (error_ulp > MaxErrorUlp) begin
            $display("FAIL: y = %0d, x = %0d, z = %0d, ideal = %0.8f, ulp error = %0.8f ulp",
                    y, x, z, ideal_ulp, error_ulp);
            num_fail++;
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
