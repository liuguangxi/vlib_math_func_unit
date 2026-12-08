//==============================================================================
// mfu_sqrt_w20.v
//
// Combinational square root approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_sqrt_w20 (
    input [19:0] a,     // input data, a[19:18] must not be 2'b00, fixed-point format ufix(20,20)
    output [19:0] z     // output data, fixed-point format ufix(20,20)
);

// Local constants
localparam [51:0] ROUND_BIAS = 52'd536870912;


// Local signals/variables
reg [45:0] coeff;
wire [21:0] base_coeff;
wire [15:0] delta_coeff;
wire [7:0] curve_coeff;
wire [5:0] segment;
wire [13:0] remainder;
wire [14:0] remainder_complement;
wire [43:0] delta_product;
wire [21:0] curve_rem_product;
wire [36:0] curve_product;
wire [38:0] curve_term;
wire [49:0] base_term;
wire [51:0] delta_term;
wire [51:0] interpolated;
wire [51:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        6'd16: coeff = 46'h200000fc1ff5;
        6'd17: coeff = 46'h20fc1ff4cfe0;
        6'd18: coeff = 46'h21f0eeee19ce;
        6'd19: coeff = 46'h22df06e7e9be;
        6'd20: coeff = 46'h23c6efe22eb1;
        6'd21: coeff = 46'h24a91ddcdba4;
        6'd22: coeff = 46'h2585f9d7e49a;
        6'd23: coeff = 46'h265dddd33f90;
        6'd24: coeff = 46'h27311ccee487;
        6'd25: coeff = 46'h280000cacb7f;
        6'd26: coeff = 46'h28cacbc6ee78;
        6'd27: coeff = 46'h2991b8c34772;
        6'd28: coeff = 46'h2a54ffbfd26c;
        6'd29: coeff = 46'h2b14d1bc8a66;
        6'd30: coeff = 46'h2bd15cb96c61;
        6'd31: coeff = 46'h2c8ac8b6755d;
        6'd32: coeff = 46'h2d413db3a058;
        6'd33: coeff = 46'h2df4ddb0ed55;
        6'd34: coeff = 46'h2ea5caae5851;
        6'd35: coeff = 46'h2f5422abde4d;
        6'd36: coeff = 46'h300000a97f4a;
        6'd37: coeff = 46'h30a97fa73947;
        6'd38: coeff = 46'h3150b8a50945;
        6'd39: coeff = 46'h31f5c2a2ef42;
        6'd40: coeff = 46'h3298b0a0e940;
        6'd41: coeff = 46'h3339999ef53d;
        6'd42: coeff = 46'h33d88f9d143b;
        6'd43: coeff = 46'h3475a29b4339;
        6'd44: coeff = 46'h3510e5998237;
        6'd45: coeff = 46'h35aa6797cf35;
        6'd46: coeff = 46'h364236962b34;
        6'd47: coeff = 46'h36d861949432;
        6'd48: coeff = 46'h376cf6930a31;
        6'd49: coeff = 46'h380000918c2f;
        6'd50: coeff = 46'h38918c90192e;
        6'd51: coeff = 46'h3921a58eb12c;
        6'd52: coeff = 46'h39b0578d542b;
        6'd53: coeff = 46'h3a3daa8c002a;
        6'd54: coeff = 46'h3ac9aa8ab629;
        6'd55: coeff = 46'h3b5460897428;
        6'd56: coeff = 46'h3bddd4883b27;
        6'd57: coeff = 46'h3c6610870b26;
        6'd58: coeff = 46'h3ced1a85e225;
        6'd59: coeff = 46'h3d72fd84c124;
        6'd60: coeff = 46'h3df7bd83a723;
        6'd61: coeff = 46'h3e7b64829422;
        6'd62: coeff = 46'h3efdf8818721;
        6'd63: coeff = 46'h3f7f7f808120;
        default: coeff = 46'd0;
    endcase
end

assign segment = a[19:14];
assign remainder = a[13:0];
assign remainder_complement = 15'd16384 - {1'b0, remainder};
assign base_coeff = coeff[45:24];
assign delta_coeff = coeff[23:8];
assign curve_coeff = coeff[7:0];
assign delta_product = ({delta_coeff, 14'd0} * remainder);
assign curve_rem_product = curve_coeff * remainder;
assign curve_product = curve_rem_product * remainder_complement;
assign curve_term = {curve_product, 2'd0};
assign base_term = {base_coeff, 28'd0};
assign delta_term = {8'd0, delta_product};
assign interpolated = {2'd0, base_term} + delta_term + {13'd0, curve_term};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[49:30];

endmodule
