//==============================================================================
// mfu_atanh_w20.v
//
// Combinational inverse hyperbolic tangent approximation for parameter w = 20.
//==============================================================================


module mfu_atanh_w20 (
    input [19:0] a,     // input data, fixed-point format ufix(20,20)
    output [19:0] z     // output data, fixed-point format ufix(20,17)
);

// Local constants
localparam [53:0] ROUND_BIAS = 54'd8589934592;


// Local signals/variables
reg [7:0] segment;
reg [15:0] t_q;
reg [49:0] coeff;
wire [21:0] coeff_a;
wire [18:0] coeff_b;
wire [8:0] coeff_c;
wire [34:0] product_b;
wire [50:0] term_b;
wire [24:0] product_c1;
wire [40:0] product_c2;
wire [53:0] base_term;
wire [53:0] polynomial;
wire [53:0] rounded_polynomial;


// Determine the nonuniform group, subsegment, and normalized coordinate
always @(*) begin
    casez (a)
        20'b0???????????????????: begin
            segment = {4'd0, a[18:15]};
            t_q = {a[14:0], 1'd0};
        end
        20'b10??????????????????: begin
            segment = {4'd1, a[17:14]};
            t_q = {a[13:0], 2'd0};
        end
        20'b110?????????????????: begin
            segment = {4'd2, a[16:13]};
            t_q = {a[12:0], 3'd0};
        end
        20'b1110????????????????: begin
            segment = {4'd3, a[15:12]};
            t_q = {a[11:0], 4'd0};
        end
        20'b11110???????????????: begin
            segment = {4'd4, a[14:11]};
            t_q = {a[10:0], 5'd0};
        end
        20'b111110??????????????: begin
            segment = {4'd5, a[13:10]};
            t_q = {a[9:0], 6'd0};
        end
        20'b1111110?????????????: begin
            segment = {4'd6, a[12:9]};
            t_q = {a[8:0], 7'd0};
        end
        20'b11111110????????????: begin
            segment = {4'd7, a[11:8]};
            t_q = {a[7:0], 8'd0};
        end
        20'b111111110???????????: begin
            segment = {4'd8, a[10:7]};
            t_q = {a[6:0], 9'd0};
        end
        20'b1111111110??????????: begin
            segment = {4'd9, a[9:6]};
            t_q = {a[5:0], 10'd0};
        end
        20'b11111111110?????????: begin
            segment = {4'd10, a[8:5]};
            t_q = {a[4:0], 11'd0};
        end
        20'b111111111110????????: begin
            segment = {4'd11, a[7:4]};
            t_q = {a[3:0], 12'd0};
        end
        20'b1111111111110???????: begin
            segment = {4'd12, a[6:3]};
            t_q = {a[2:0], 13'd0};
        end
        20'b11111111111110??????: begin
            segment = {4'd13, a[5:2]};
            t_q = {a[1:0], 14'd0};
        end
        20'b111111111111110?????: begin
            segment = {4'd14, a[4:1]};
            t_q = {a[0:0], 15'd0};
        end
        20'b111111111111111?????: begin
            segment = {4'd15, a[4:1]};
            t_q = {a[0:0], 15'd0};
        end
        default: begin
            segment = 8'd0;
            t_q = 16'd0;
        end
    endcase
end


// Read the fixed-point quadratic coefficients for the selected segment
always @(*) begin
    case (segment)
        8'd0: coeff = 50'h00000007ffa08;
        8'd1: coeff = 50'h0040060801a18;
        8'd2: coeff = 50'h00802b0807a29;
        8'd3: coeff = 50'h00c0910811c39;
        8'd4: coeff = 50'h010159082024b;
        8'd5: coeff = 50'h0142a50832c5d;
        8'd6: coeff = 50'h018499084a271;
        8'd7: coeff = 50'h01c75c0866686;
        8'd8: coeff = 50'h020b16088809d;
        8'd9: coeff = 50'h024ff408af4b7;
        8'd10: coeff = 50'h02962608dd0d3;
        8'd11: coeff = 50'h02dde10911af3;
        8'd12: coeff = 50'h032762094e517;
        8'd13: coeff = 50'h0372eb0993d40;
        8'd14: coeff = 50'h03c0ca09e3b70;
        8'd15: coeff = 50'h0411580a3f7a8;
        8'd16: coeff = 50'h0464fb0555276;
        8'd17: coeff = 50'h04901a0572a7f;
        8'd18: coeff = 50'h04bc2e0592689;
        8'd19: coeff = 50'h04e94b05b4a94;
        8'd20: coeff = 50'h05178405d9aa0;
        8'd21: coeff = 50'h0546f20601cae;
        8'd22: coeff = 50'h0577af062d4bd;
        8'd23: coeff = 50'h05a9d6065c6ce;
        8'd24: coeff = 50'h05dd88068fee1;
        8'd25: coeff = 50'h0612e906c84f7;
        8'd26: coeff = 50'h064a230706110;
        8'd27: coeff = 50'h0683630749f2d;
        8'd28: coeff = 50'h06bee0079514e;
        8'd29: coeff = 50'h06fcd607e8574;
        8'd30: coeff = 50'h073d8e08455a1;
        8'd31: coeff = 50'h07815a08ad7d7;
        8'd32: coeff = 50'h07c89d0492282;
        8'd33: coeff = 50'h07edaf04b288a;
        8'd34: coeff = 50'h0813cd04d5094;
        8'd35: coeff = 50'h083b0a04fa09f;
        8'd36: coeff = 50'h0863790521cab;
        8'd37: coeff = 50'h088d32054c6b8;
        8'd38: coeff = 50'h08b84e057a6c7;
        8'd39: coeff = 50'h08e4e805ac2d8;
        8'd40: coeff = 50'h09132205e22eb;
        8'd41: coeff = 50'h09431e061cd01;
        8'd42: coeff = 50'h097506065cf19;
        8'd43: coeff = 50'h09a90706a3336;
        8'd44: coeff = 50'h09df5606f0756;
        8'd45: coeff = 50'h0a18310745f7d;
        8'd46: coeff = 50'h0a53de07a51aa;
        8'd47: coeff = 50'h0a92b1080f5df;
        8'd48: coeff = 50'h0ad50b0444284;
        8'd49: coeff = 50'h0af7b0046508c;
        8'd50: coeff = 50'h0b1b640488096;
        8'd51: coeff = 50'h0b403a04ad8a1;
        8'd52: coeff = 50'h0b664704d5cad;
        8'd53: coeff = 50'h0b8da20500eba;
        8'd54: coeff = 50'h0bb663052f6c9;
        8'd55: coeff = 50'h0be0a80561ada;
        8'd56: coeff = 50'h0c0c8f05980ed;
        8'd57: coeff = 50'h0c3a3c05d3302;
        8'd58: coeff = 50'h0c69d80613d1b;
        8'd59: coeff = 50'h0c9b92065a737;
        8'd60: coeff = 50'h0ccf9d06a8358;
        8'd61: coeff = 50'h0d063806fe37f;
        8'd62: coeff = 50'h0d3fa8075dbac;
        8'd63: coeff = 50'h0d7c4207c87e1;
        8'd64: coeff = 50'h0dbc670420e84;
        8'd65: coeff = 50'h0dddf20441e8d;
        8'd66: coeff = 50'h0e008e0465097;
        8'd67: coeff = 50'h0e244c048aaa1;
        8'd68: coeff = 50'h0e494304b2ead;
        8'd69: coeff = 50'h0e6f8704de2bb;
        8'd70: coeff = 50'h0e9733050ccc9;
        8'd71: coeff = 50'h0ec064053f2da;
        8'd72: coeff = 50'h0eeb370575aed;
        8'd73: coeff = 50'h0f17d205b0f03;
        8'd74: coeff = 50'h0f465c05f191c;
        8'd75: coeff = 50'h0f77050638738;
        8'd76: coeff = 50'h0faa000686559;
        8'd77: coeff = 50'h0fdf8b06dc57f;
        8'd78: coeff = 50'h1017ee073bfac;
        8'd79: coeff = 50'h10537a07a6de2;
        8'd80: coeff = 50'h1092920410084;
        8'd81: coeff = 50'h10b397043128d;
        8'd82: coeff = 50'h10d5ac0454497;
        8'd83: coeff = 50'h10f8e50479ea1;
        8'd84: coeff = 50'h111d5604a24ad;
        8'd85: coeff = 50'h11431504cd8bb;
        8'd86: coeff = 50'h116a3d04fc2ca;
        8'd87: coeff = 50'h1192e8052e8da;
        8'd88: coeff = 50'h11bd3605650ed;
        8'd89: coeff = 50'h11e94d05a0703;
        8'd90: coeff = 50'h12175305e111c;
        8'd91: coeff = 50'h1247770627f38;
        8'd92: coeff = 50'h1279ef0675d59;
        8'd93: coeff = 50'h12aef606cbf7f;
        8'd94: coeff = 50'h12e6d5072b9ac;
        8'd95: coeff = 50'h1321de07967e2;
        8'd96: coeff = 50'h1360730407e84;
        8'd97: coeff = 50'h1381360428e8d;
        8'd98: coeff = 50'h13a30a044c297;
        8'd99: coeff = 50'h13c6020471ca1;
        8'd100: coeff = 50'h13ea31049a0ad;
        8'd101: coeff = 50'h140faf04c56bb;
        8'd102: coeff = 50'h14369504f40ca;
        8'd103: coeff = 50'h145eff05266da;
        8'd104: coeff = 50'h14890c055ceed;
        8'd105: coeff = 50'h14b4e20598503;
        8'd106: coeff = 50'h14e2a705d8f1c;
        8'd107: coeff = 50'h15128a061fd38;
        8'd108: coeff = 50'h1544c0066db59;
        8'd109: coeff = 50'h15798706c3d7f;
        8'd110: coeff = 50'h15b12507237ac;
        8'd111: coeff = 50'h15ebed078e5e2;
        8'd112: coeff = 50'h162a410403e84;
        8'd113: coeff = 50'h164ae40424e8d;
        8'd114: coeff = 50'h166c980448097;
        8'd115: coeff = 50'h168f6f046daa1;
        8'd116: coeff = 50'h16b37e04960ad;
        8'd117: coeff = 50'h16d8dc04c16bb;
        8'd118: coeff = 50'h16ffa104f00ca;
        8'd119: coeff = 50'h1727eb05226da;
        8'd120: coeff = 50'h1751d80558eed;
        8'd121: coeff = 50'h177d8d0594303;
        8'd122: coeff = 50'h17ab3205d4f1c;
        8'd123: coeff = 50'h17daf5061bd38;
        8'd124: coeff = 50'h180d0b0669b59;
        8'd125: coeff = 50'h1841b206bfd7f;
        8'd126: coeff = 50'h18792f071f7ac;
        8'd127: coeff = 50'h18b3d7078a5e2;
        8'd128: coeff = 50'h18f20b0401c84;
        8'd129: coeff = 50'h19129e0422e8d;
        8'd130: coeff = 50'h1934410446097;
        8'd131: coeff = 50'h195709046baa1;
        8'd132: coeff = 50'h197b0804940ad;
        8'd133: coeff = 50'h19a05504bf4bb;
        8'd134: coeff = 50'h19c70b04ee0ca;
        8'd135: coeff = 50'h19ef4405206da;
        8'd136: coeff = 50'h1a19210556eed;
        8'd137: coeff = 50'h1a44c60592303;
        8'd138: coeff = 50'h1a725b05d2f1c;
        8'd139: coeff = 50'h1aa20e0619d38;
        8'd140: coeff = 50'h1ad4140667b59;
        8'd141: coeff = 50'h1b08aa06bdd7f;
        8'd142: coeff = 50'h1b4018071d7ac;
        8'd143: coeff = 50'h1b7ab007885e1;
        8'd144: coeff = 50'h1bb8d40400c84;
        8'd145: coeff = 50'h1bd95e0421e8d;
        8'd146: coeff = 50'h1bfafa0445097;
        8'd147: coeff = 50'h1c1db9046aaa1;
        8'd148: coeff = 50'h1c41b004930ad;
        8'd149: coeff = 50'h1c66f604be6bb;
        8'd150: coeff = 50'h1c8da304ed0c9;
        8'd151: coeff = 50'h1cb5d5051f6da;
        8'd152: coeff = 50'h1cdfaa0555eed;
        8'd153: coeff = 50'h1d0b470591303;
        8'd154: coeff = 50'h1d38d405d1f1b;
        8'd155: coeff = 50'h1d687f0618d38;
        8'd156: coeff = 50'h1d9a7d0666b59;
        8'd157: coeff = 50'h1dcf0b06bcd7f;
        8'd158: coeff = 50'h1e0670071c7ac;
        8'd159: coeff = 50'h1e410007875e1;
        8'd160: coeff = 50'h1e7f1c0400684;
        8'd161: coeff = 50'h1e9fa3042168d;
        8'd162: coeff = 50'h1ec13b0444896;
        8'd163: coeff = 50'h1ee3f6046a2a1;
        8'd164: coeff = 50'h1f07e904928ad;
        8'd165: coeff = 50'h1f2d2a04bdeba;
        8'd166: coeff = 50'h1f53d404ec8c9;
        8'd167: coeff = 50'h1f7c01051eeda;
        8'd168: coeff = 50'h1fa5d205556ed;
        8'd169: coeff = 50'h1fd16b0590d03;
        8'd170: coeff = 50'h1ffef405d171b;
        8'd171: coeff = 50'h202e9b0618538;
        8'd172: coeff = 50'h2060950666358;
        8'd173: coeff = 50'h20951f06bc57e;
        8'd174: coeff = 50'h20cc81071bfab;
        8'd175: coeff = 50'h21070d0786de1;
        8'd176: coeff = 50'h2145250400284;
        8'd177: coeff = 50'h2165a9042128d;
        8'd178: coeff = 50'h21873f0444496;
        8'd179: coeff = 50'h21a9f8046a0a1;
        8'd180: coeff = 50'h21cde904924ad;
        8'd181: coeff = 50'h21f32904bdaba;
        8'd182: coeff = 50'h2219d004ec4c9;
        8'd183: coeff = 50'h2241fc051eada;
        8'd184: coeff = 50'h226bcb05552ed;
        8'd185: coeff = 50'h2297620590902;
        8'd186: coeff = 50'h22c4e805d131b;
        8'd187: coeff = 50'h22f48d0618137;
        8'd188: coeff = 50'h2326850665f58;
        8'd189: coeff = 50'h235b0e06bc17e;
        8'd190: coeff = 50'h23926d071bdab;
        8'd191: coeff = 50'h23ccf70786be0;
        8'd192: coeff = 50'h240b0d0400084;
        8'd193: coeff = 50'h242b91042108c;
        8'd194: coeff = 50'h244d250444496;
        8'd195: coeff = 50'h246fdd0469ea1;
        8'd196: coeff = 50'h2493cd04924ad;
        8'd197: coeff = 50'h24b90c04bd8ba;
        8'd198: coeff = 50'h24dfb204ec2c9;
        8'd199: coeff = 50'h2507dd051e8d9;
        8'd200: coeff = 50'h2531ab05552ec;
        8'd201: coeff = 50'h255d410590702;
        8'd202: coeff = 50'h258ac705d131a;
        8'd203: coeff = 50'h25ba6b0618136;
        8'd204: coeff = 50'h25ec620665f57;
        8'd205: coeff = 50'h2620e906bc17d;
        8'd206: coeff = 50'h265847071bda9;
        8'd207: coeff = 50'h2692d00786bde;
        8'd208: coeff = 50'h26d0e50400083;
        8'd209: coeff = 50'h26f169042108c;
        8'd210: coeff = 50'h2712fd0444495;
        8'd211: coeff = 50'h2735b40469ea0;
        8'd212: coeff = 50'h2759a404922ac;
        8'd213: coeff = 50'h277ee204bd8b9;
        8'd214: coeff = 50'h27a58804ec2c8;
        8'd215: coeff = 50'h27cdb2051e8d8;
        8'd216: coeff = 50'h27f77f05552eb;
        8'd217: coeff = 50'h2823150590900;
        8'd218: coeff = 50'h28509a05d1318;
        8'd219: coeff = 50'h28803d0618134;
        8'd220: coeff = 50'h28b2340666154;
        8'd221: coeff = 50'h28e6bb06bc37a;
        8'd222: coeff = 50'h291e19071bfa6;
        8'd223: coeff = 50'h2958a10786fda;
        8'd224: coeff = 50'h2996b60408200;
        8'd225: coeff = 50'h29b7390429a00;
        8'd226: coeff = 50'h29d8cd044d800;
        8'd227: coeff = 50'h29fb840473e00;
        8'd228: coeff = 50'h2a1f73049ce00;
        8'd229: coeff = 50'h2a44b104c9000;
        8'd230: coeff = 50'h2a6b5704f8a00;
        8'd231: coeff = 50'h2a9380052c000;
        8'd232: coeff = 50'h2abd4e0563c00;
        8'd233: coeff = 50'h2ae8e305a0800;
        8'd234: coeff = 50'h2b166805e2a00;
        8'd235: coeff = 50'h2b460b062b400;
        8'd236: coeff = 50'h2b7801067b400;
        8'd237: coeff = 50'h2bac8806d3c00;
        8'd238: coeff = 50'h2be3e50736400;
        8'd239: coeff = 50'h2c1e6d07a4800;
        8'd240: coeff = 50'h2c5c820820c00;
        8'd241: coeff = 50'h2c9e9908adc00;
        8'd242: coeff = 50'h2ce53f094f600;
        8'd243: coeff = 50'h2d31220a0a600;
        8'd244: coeff = 50'h2d83190ae5400;
        8'd245: coeff = 50'h2ddc330be8c00;
        8'd246: coeff = 50'h2e3dcc0d21a00;
        8'd247: coeff = 50'h2ea9b00ea2000;
        8'd248: coeff = 50'h2f224c1085a00;
        8'd249: coeff = 50'h2fab0912f8c00;
        8'd250: coeff = 50'h3048e31646600;
        8'd251: coeff = 50'h3103961af9000;
        8'd252: coeff = 50'h31e816222f200;
        8'd253: coeff = 50'h330eac2eaca00;
        8'd254: coeff = 50'h34addf49a5a00;
        8'd255: coeff = 50'h3773a7b172200;
        default: coeff = 50'd0;
    endcase
end


// Evaluate and round the unsigned quadratic polynomial
assign coeff_a = coeff[49:28];
assign coeff_b = coeff[27:9];
assign coeff_c = coeff[8:0];
assign base_term = {coeff_a, 32'd0};
assign product_b = coeff_b * t_q;
assign term_b = {product_b, 16'd0};
assign product_c1 = coeff_c * t_q;
assign product_c2 = product_c1 * t_q;
assign polynomial = base_term + term_b + product_c2;
assign rounded_polynomial = polynomial + ROUND_BIAS;
assign z = rounded_polynomial[53:34];

endmodule
