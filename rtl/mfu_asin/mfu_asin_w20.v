//==============================================================================
// mfu_asin_w20.v
//
// Combinational inverse sine approximation for parameter w = 20.
//==============================================================================


module mfu_asin_w20 (
    input [19:0] a,     // input data, fixed-point format ufix(20,20)
    output [19:0] z     // output data, fixed-point format ufix(20,21)
);

// Local constants
localparam [53:0] ROUND_BIAS = 54'd8589934592;


// Local signals/variables
reg [7:0] segment;
reg [15:0] t_q;
reg [49:0] coeff;
wire [21:0] coeff_a;
wire [16:0] coeff_b;
wire [10:0] coeff_c;
wire [53:0] term_a;
wire [32:0] product_b;
wire [48:0] term_b;
wire [26:0] product_c1;
wire [42:0] product_c2;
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
            t_q = {a[0], 15'd0};
        end
        20'b111111111111111?????: begin
            segment = {4'd15, a[4:1]};
            t_q = {a[0], 15'd0};
        end
        default: begin
            segment = 8'd0;
            t_q = 16'd0;
        end
    endcase
end


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        8'd0: coeff = 50'h000000a2f5814;
        8'd1: coeff = 50'h014601a30a03d;
        8'd2: coeff = 50'h028c53a347867;
        8'd3: coeff = 50'h03d34aa3ae091;
        8'd4: coeff = 50'h051b38a43f0bd;
        8'd5: coeff = 50'h066474a4fc0ea;
        8'd6: coeff = 50'h07af58a5e611a;
        8'd7: coeff = 50'h08fc3fa70014d;
        8'd8: coeff = 50'h0a4b8ea84c983;
        8'd9: coeff = 50'h0b9daba9cf1bd;
        8'd10: coeff = 50'h0cf306ab8b1fc;
        8'd11: coeff = 50'h0e4c19ad86241;
        8'd12: coeff = 50'h0fa968afc6a8d;
        8'd13: coeff = 50'h110b84b252ae2;
        8'd14: coeff = 50'h12730db534342;
        8'd15: coeff = 50'h13e0bab8753b0;
        8'd16: coeff = 50'h1555565e16903;
        8'd17: coeff = 50'h1612865f19114;
        8'd18: coeff = 50'h16d1cc602d126;
        8'd19: coeff = 50'h17934d615313a;
        8'd20: coeff = 50'h18572d628c94f;
        8'd21: coeff = 50'h191d9663dc167;
        8'd22: coeff = 50'h19e6b66543181;
        8'd23: coeff = 50'h1ab2bd66c399d;
        8'd24: coeff = 50'h1b81e168601bc;
        8'd25: coeff = 50'h1c545e6a1c1df;
        8'd26: coeff = 50'h1d2a776bfb206;
        8'd27: coeff = 50'h1e04746e00a32;
        8'd28: coeff = 50'h1ee2a77031a63;
        8'd29: coeff = 50'h1fc56f729429a;
        8'd30: coeff = 50'h20ad32752dada;
        8'd31: coeff = 50'h219a697807324;
        8'd32: coeff = 50'h228d9c3d980d9;
        8'd33: coeff = 50'h2309a53e710e4;
        8'd34: coeff = 50'h23876b3f550f1;
        8'd35: coeff = 50'h24070640458fe;
        8'd36: coeff = 50'h248890414410d;
        8'd37: coeff = 50'h250c26425191e;
        8'd38: coeff = 50'h2591e7436f130;
        8'd39: coeff = 50'h2619f5449e944;
        8'd40: coeff = 50'h26a47645e215a;
        8'd41: coeff = 50'h273194473b172;
        8'd42: coeff = 50'h27c17d48ad18d;
        8'd43: coeff = 50'h2854654a3a1ac;
        8'd44: coeff = 50'h28ea854be59cf;
        8'd45: coeff = 50'h2984204db41f6;
        8'd46: coeff = 50'h2a217f4fa9a23;
        8'd47: coeff = 50'h2ac2f651cc257;
        8'd48: coeff = 50'h2b68e62a138a1;
        8'd49: coeff = 50'h2bbdaf2ab48a9;
        8'd50: coeff = 50'h2c13c12b5e0b2;
        8'd51: coeff = 50'h2c6b2f2c100bc;
        8'd52: coeff = 50'h2cc40b2ccb8c6;
        8'd53: coeff = 50'h2d1e682d920d2;
        8'd54: coeff = 50'h2d7a5e2e638df;
        8'd55: coeff = 50'h2dd8052f428ed;
        8'd56: coeff = 50'h2e3777302f0fc;
        8'd57: coeff = 50'h2e98d2312b90e;
        8'd58: coeff = 50'h2efc363239121;
        8'd59: coeff = 50'h2f61ca335a137;
        8'd60: coeff = 50'h2fc9b53490950;
        8'd61: coeff = 50'h30342635e016c;
        8'd62: coeff = 50'h30a152374b18c;
        8'd63: coeff = 50'h31117538d69b1;
        8'd64: coeff = 50'h3184d31d45074;
        8'd65: coeff = 50'h31bfd11db907a;
        8'd66: coeff = 50'h31fbbc1e33080;
        8'd67: coeff = 50'h3238a21eb3087;
        8'd68: coeff = 50'h32768f1f3a08f;
        8'd69: coeff = 50'h32b5921fc8897;
        8'd70: coeff = 50'h32f5ba205f8a0;
        8'd71: coeff = 50'h33371920ff0aa;
        8'd72: coeff = 50'h3379c121a90b5;
        8'd73: coeff = 50'h33bdc8225d8c1;
        8'd74: coeff = 50'h340345231f0cf;
        8'd75: coeff = 50'h344a5223ed8de;
        8'd76: coeff = 50'h34930c24cc0f0;
        8'd77: coeff = 50'h34dd9425bb904;
        8'd78: coeff = 50'h352a1026bf11b;
        8'd79: coeff = 50'h3578a927d9935;
        8'd80: coeff = 50'h35c9911488053;
        8'd81: coeff = 50'h35f2f414db057;
        8'd82: coeff = 50'h361d01153185b;
        8'd83: coeff = 50'h3647bf158d060;
        8'd84: coeff = 50'h36733a15ed866;
        8'd85: coeff = 50'h369f7a165306b;
        8'd86: coeff = 50'h36cc8b16be072;
        8'd87: coeff = 50'h36fa7a1730079;
        8'd88: coeff = 50'h37295317a9081;
        8'd89: coeff = 50'h3759251829889;
        8'd90: coeff = 50'h378a0218b3093;
        8'd91: coeff = 50'h37bbfb194609e;
        8'd92: coeff = 50'h37ef2519e40ab;
        8'd93: coeff = 50'h3823981a8e8b9;
        8'd94: coeff = 50'h38596e1b470c9;
        8'd95: coeff = 50'h3890c41c0f0db;
        8'd96: coeff = 50'h38c9be0e7603b;
        8'd97: coeff = 50'h38e6e50eb083e;
        8'd98: coeff = 50'h3904840eee841;
        8'd99: coeff = 50'h3922a20f2f044;
        8'd100: coeff = 50'h3941440f73848;
        8'd101: coeff = 50'h3960740fbb84c;
        8'd102: coeff = 50'h3980371007851;
        8'd103: coeff = 50'h39a0971058856;
        8'd104: coeff = 50'h39c19e10ae05b;
        8'd105: coeff = 50'h39e3561109861;
        8'd106: coeff = 50'h3a05ca116b068;
        8'd107: coeff = 50'h3a290911d3070;
        8'd108: coeff = 50'h3a4d1f1243079;
        8'd109: coeff = 50'h3a721f12bc083;
        8'd110: coeff = 50'h3a981a133e88e;
        8'd111: coeff = 50'h3abf2513cc89b;
        8'd112: coeff = 50'h3ae75a0a3482a;
        8'd113: coeff = 50'h3afbed0a5e02c;
        8'd114: coeff = 50'h3b10d50a8a02e;
        8'd115: coeff = 50'h3b26170ab8030;
        8'd116: coeff = 50'h3b3bb70ae8033;
        8'd117: coeff = 50'h3b51ba0b1b036;
        8'd118: coeff = 50'h3b68270b51039;
        8'd119: coeff = 50'h3b7f020b8a83d;
        8'd120: coeff = 50'h3b96540bc7041;
        8'd121: coeff = 50'h3bae220c07845;
        8'd122: coeff = 50'h3bc6770c4c84a;
        8'd123: coeff = 50'h3bdf5a0c9684f;
        8'd124: coeff = 50'h3bf8d70ce6056;
        8'd125: coeff = 50'h3c12f80d3b85d;
        8'd126: coeff = 50'h3c2dcb0d98065;
        8'd127: coeff = 50'h3c49600dfc86e;
        8'd128: coeff = 50'h3c65c7073581d;
        8'd129: coeff = 50'h3c744f075301f;
        8'd130: coeff = 50'h3c83140772021;
        8'd131: coeff = 50'h3c92180792822;
        8'd132: coeff = 50'h3ca16007b4824;
        8'd133: coeff = 50'h3cb0ed07d9026;
        8'd134: coeff = 50'h3cc0c507ff028;
        8'd135: coeff = 50'h3cd0eb082782b;
        8'd136: coeff = 50'h3ce165085282e;
        8'd137: coeff = 50'h3cf2380880031;
        8'd138: coeff = 50'h3d036908b1034;
        8'd139: coeff = 50'h3d14ff08e5038;
        8'd140: coeff = 50'h3d2702091d83d;
        8'd141: coeff = 50'h3d3979095a042;
        8'd142: coeff = 50'h3d4c6e099b847;
        8'd143: coeff = 50'h3d5fec09e284e;
        8'd144: coeff = 50'h3d73ff0518815;
        8'd145: coeff = 50'h3d7e44052d016;
        8'd146: coeff = 50'h3d88b50543017;
        8'd147: coeff = 50'h3d9352055a018;
        8'd148: coeff = 50'h3d9e1e057281a;
        8'd149: coeff = 50'h3da91c058c01b;
        8'd150: coeff = 50'h3db44f05a701d;
        8'd151: coeff = 50'h3dbfb905c381e;
        8'd152: coeff = 50'h3dcb5f05e2020;
        8'd153: coeff = 50'h3dd7430602023;
        8'd154: coeff = 50'h3de36a0624825;
        8'd155: coeff = 50'h3defd80649828;
        8'd156: coeff = 50'h3dfc94067182b;
        8'd157: coeff = 50'h3e09a1069c02e;
        8'd158: coeff = 50'h3e170806ca832;
        8'd159: coeff = 50'h3e24cf06fd037;
        8'd160: coeff = 50'h3e3300039a00f;
        8'd161: coeff = 50'h3e3a4303a900f;
        8'd162: coeff = 50'h3e41a403b8810;
        8'd163: coeff = 50'h3e492503c8811;
        8'd164: coeff = 50'h3e50c703d9812;
        8'd165: coeff = 50'h3e588d03ec013;
        8'd166: coeff = 50'h3e607803ff014;
        8'd167: coeff = 50'h3e688a0413015;
        8'd168: coeff = 50'h3e70c50428817;
        8'd169: coeff = 50'h3e792d043f818;
        8'd170: coeff = 50'h3e81c5045801a;
        8'd171: coeff = 50'h3e8a8f047201c;
        8'd172: coeff = 50'h3e938f048e01e;
        8'd173: coeff = 50'h3e9cca04ac821;
        8'd174: coeff = 50'h3ea64304cd024;
        8'd175: coeff = 50'h3eb00104f0827;
        8'd176: coeff = 50'h3eba0a028c00a;
        8'd177: coeff = 50'h3ebf2c029680b;
        8'd178: coeff = 50'h3ec46402a180b;
        8'd179: coeff = 50'h3ec9b202ad00c;
        8'd180: coeff = 50'h3ecf1702b900d;
        8'd181: coeff = 50'h3ed49602c580d;
        8'd182: coeff = 50'h3eda2f02d300e;
        8'd183: coeff = 50'h3edfe402e180f;
        8'd184: coeff = 50'h3ee5b602f0810;
        8'd185: coeff = 50'h3eeba80301011;
        8'd186: coeff = 50'h3ef1bb0312012;
        8'd187: coeff = 50'h3ef7f20324814;
        8'd188: coeff = 50'h3efe4f0338815;
        8'd189: coeff = 50'h3f04d5034e017;
        8'd190: coeff = 50'h3f0b880365019;
        8'd191: coeff = 50'h3f126c037e81b;
        8'd192: coeff = 50'h3f198401cd007;
        8'd193: coeff = 50'h3f1d2501d4808;
        8'd194: coeff = 50'h3f20d501dc008;
        8'd195: coeff = 50'h3f249601e4009;
        8'd196: coeff = 50'h3f286701ed009;
        8'd197: coeff = 50'h3f2c4901f600a;
        8'd198: coeff = 50'h3f303e01ff80a;
        8'd199: coeff = 50'h3f3447020980b;
        8'd200: coeff = 50'h3f3865021400b;
        8'd201: coeff = 50'h3f3c99021f80c;
        8'd202: coeff = 50'h3f40e5022c00d;
        8'd203: coeff = 50'h3f4549023900e;
        8'd204: coeff = 50'h3f49c9024700f;
        8'd205: coeff = 50'h3f4e660256010;
        8'd206: coeff = 50'h3f53230266812;
        8'd207: coeff = 50'h3f58020278813;
        8'd208: coeff = 50'h3f5d060146005;
        8'd209: coeff = 50'h3f5f97014b005;
        8'd210: coeff = 50'h3f62330150806;
        8'd211: coeff = 50'h3f64da0156806;
        8'd212: coeff = 50'h3f678d015c806;
        8'd213: coeff = 50'h3f6a4c0163007;
        8'd214: coeff = 50'h3f6d180169807;
        8'd215: coeff = 50'h3f6ff30171008;
        8'd216: coeff = 50'h3f72dc0178808;
        8'd217: coeff = 50'h3f75d50180809;
        8'd218: coeff = 50'h3f78de0189009;
        8'd219: coeff = 50'h3f7bf9019280a;
        8'd220: coeff = 50'h3f7f28019c80b;
        8'd221: coeff = 50'h3f826b01a700b;
        8'd222: coeff = 50'h3f85c501b280c;
        8'd223: coeff = 50'h3f893601bf00e;
        8'd224: coeff = 50'h3f8cc200e6804;
        8'd225: coeff = 50'h3f8e9300ea004;
        8'd226: coeff = 50'h3f906b00ee004;
        8'd227: coeff = 50'h3f924b00f2004;
        8'd228: coeff = 50'h3f943400f6804;
        8'd229: coeff = 50'h3f962500fb005;
        8'd230: coeff = 50'h3f982000ff805;
        8'd231: coeff = 50'h3f9a240105005;
        8'd232: coeff = 50'h3f9c33010a006;
        8'd233: coeff = 50'h3f9e4d0110006;
        8'd234: coeff = 50'h3fa0730116006;
        8'd235: coeff = 50'h3fa2a5011c807;
        8'd236: coeff = 50'h3fa4e50123807;
        8'd237: coeff = 50'h3fa733012b008;
        8'd238: coeff = 50'h3fa9920133809;
        8'd239: coeff = 50'h3fac01013c00a;
        8'd240: coeff = 50'h3fae83014600a;
        8'd241: coeff = 50'h3fb11a015080c;
        8'd242: coeff = 50'h3fb3c7015c80d;
        8'd243: coeff = 50'h3fb68c016980e;
        8'd244: coeff = 50'h3fb96e0178810;
        8'd245: coeff = 50'h3fbc6f0189012;
        8'd246: coeff = 50'h3fbf94019c015;
        8'd247: coeff = 50'h3fc2e201b2819;
        8'd248: coeff = 50'h3fc66101cd01e;
        8'd249: coeff = 50'h3fca1a01ec825;
        8'd250: coeff = 50'h3fce19021402f;
        8'd251: coeff = 50'h3fd272024683f;
        8'd252: coeff = 50'h3fd742028b05a;
        8'd253: coeff = 50'h3fdcb702ef08f;
        8'd254: coeff = 50'h3fe331039491c;
        8'd255: coeff = 50'h3feba404ebc1a;
        default: coeff = 50'd0;
    endcase
end


// Evaluate and round the unsigned quadratic polynomial
assign coeff_a = coeff[49:28];
assign coeff_b = coeff[27:11];
assign coeff_c = coeff[10:0];
assign term_a = {coeff_a, 32'd0};
assign product_b = coeff_b * t_q;
assign term_b = {product_b, 16'd0};
assign product_c1 = coeff_c * t_q;
assign product_c2 = product_c1 * t_q;
assign polynomial = term_a + term_b + product_c2;
assign rounded_polynomial = polynomial + ROUND_BIAS;
assign z = rounded_polynomial[53:34];

endmodule
