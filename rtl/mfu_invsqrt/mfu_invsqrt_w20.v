//==============================================================================
// mfu_invsqrt_w20.v
//
// Combinational reciprocal square root approximation corresponding to parameter w = 20.
//==============================================================================


module mfu_invsqrt_w20 (
    input [19:0] a,     // input data, a[19:18] must not be 2'b00, fixed-point format ufix(20,20)
    output [21:0] z     // output data, fixed-point format ufix(22,20)
);

// Local constants
localparam [24:0] ROUND_BIAS = 25'd16777216;


// Local signals/variables
reg [52:0] coeff;
wire [22:0] base_lut;
wire [15:0] drop_lut;
wire [13:0] curve_lut;
wire [7:0] segment;
wire [11:0] remainder;
wire [27:0] drop_product;
wire [37:0] curve_product;
wire [25:0] curve_partial;
wire [46:0] base_term;
wire [46:0] drop_term;
wire [46:0] curve_term;
wire [46:0] interpolated;
wire [46:0] rounded_interpolated;


// Read the Q1 endpoint and midpoint-curvature coefficients
always @(*) begin
    case (segment)
        8'd64: coeff = 53'h1000001fa1405e;
        8'd65: coeff = 53'h0fe05edee8805b;
        8'd66: coeff = 53'h0fc1765e36c057;
        8'd67: coeff = 53'h0fa33f9d8b8054;
        8'd68: coeff = 53'h0f85b45ce68051;
        8'd69: coeff = 53'h0f68cddc47404e;
        8'd70: coeff = 53'h0f4c869badc04b;
        8'd71: coeff = 53'h0f30d89b19c049;
        8'd72: coeff = 53'h0f15bf1a8ac046;
        8'd73: coeff = 53'h0efb345a008044;
        8'd74: coeff = 53'h0ee133d97ac042;
        8'd75: coeff = 53'h0ec7b918f9c040;
        8'd76: coeff = 53'h0eaebf587cc03d;
        8'd77: coeff = 53'h0e96429803c03b;
        8'd78: coeff = 53'h0e7e3ed78ec03a;
        8'd79: coeff = 53'h0e66b0571d4038;
        8'd80: coeff = 53'h0e4f9316af4036;
        8'd81: coeff = 53'h0e38e39644c034;
        8'd82: coeff = 53'h0e229ed5dd8033;
        8'd83: coeff = 53'h0e0cc155794031;
        8'd84: coeff = 53'h0df74855180030;
        8'd85: coeff = 53'h0de23054b9802f;
        8'd86: coeff = 53'h0dcd76d45dc02d;
        8'd87: coeff = 53'h0db9195404802c;
        8'd88: coeff = 53'h0da51493ae002b;
        8'd89: coeff = 53'h0d9166d359c02a;
        8'd90: coeff = 53'h0d7e0d1307c028;
        8'd91: coeff = 53'h0d6b0512b84027;
        8'd92: coeff = 53'h0d584cd26ac026;
        8'd93: coeff = 53'h0d45e2521f4025;
        8'd94: coeff = 53'h0d33c2d1d5c024;
        8'd95: coeff = 53'h0d21ed118e4023;
        8'd96: coeff = 53'h0d105ed1488022;
        8'd97: coeff = 53'h0cff161104c022;
        8'd98: coeff = 53'h0cee1150c28021;
        8'd99: coeff = 53'h0cdd4ed0820020;
        8'd100: coeff = 53'h0cccccd043001f;
        8'd101: coeff = 53'h0cbc89d005c01e;
        8'd102: coeff = 53'h0cac840fc9c01e;
        8'd103: coeff = 53'h0c9cba0f8f801d;
        8'd104: coeff = 53'h0c8d2acf56401c;
        8'd105: coeff = 53'h0c7dd44f1ec01c;
        8'd106: coeff = 53'h0c6eb5cee8401b;
        8'd107: coeff = 53'h0c5fcd4eb3401a;
        8'd108: coeff = 53'h0c511a4e7f401a;
        8'd109: coeff = 53'h0c429b0e4c8019;
        8'd110: coeff = 53'h0c344e8e1b0019;
        8'd111: coeff = 53'h0c26338dea8018;
        8'd112: coeff = 53'h0c18490dbb0017;
        8'd113: coeff = 53'h0c0a8dcd8cc017;
        8'd114: coeff = 53'h0bfd010d5f8016;
        8'd115: coeff = 53'h0befa1cd330016;
        8'd116: coeff = 53'h0be26ecd078015;
        8'd117: coeff = 53'h0bd5670cdd0015;
        8'd118: coeff = 53'h0bc88a0cb38015;
        8'd119: coeff = 53'h0bbbd68c8ac014;
        8'd120: coeff = 53'h0baf4bcc630014;
        8'd121: coeff = 53'h0ba2e8cc3bc013;
        8'd122: coeff = 53'h0b96ad0c158013;
        8'd123: coeff = 53'h0b8a974bf00013;
        8'd124: coeff = 53'h0b7ea74bcb4012;
        8'd125: coeff = 53'h0b72dc0ba74012;
        8'd126: coeff = 53'h0b67348b840011;
        8'd127: coeff = 53'h0b5bb08b618011;
        8'd128: coeff = 53'h0b504f4b3f8011;
        8'd129: coeff = 53'h0b450fcb1e4010;
        8'd130: coeff = 53'h0b39f18afd8010;
        8'd131: coeff = 53'h0b2ef40add8010;
        8'd132: coeff = 53'h0b24168abe0010;
        8'd133: coeff = 53'h0b19588a9f400f;
        8'd134: coeff = 53'h0b0eb94a81000f;
        8'd135: coeff = 53'h0b04388a63400f;
        8'd136: coeff = 53'h0af9d54a46000e;
        8'd137: coeff = 53'h0aef8f4a29800e;
        8'd138: coeff = 53'h0ae565ca0d400e;
        8'd139: coeff = 53'h0adb5889f1c00e;
        8'd140: coeff = 53'h0ad166c9d6800d;
        8'd141: coeff = 53'h0ac79049bc000d;
        8'd142: coeff = 53'h0abdd449a1c00d;
        8'd143: coeff = 53'h0ab432c988000d;
        8'd144: coeff = 53'h0aaaaac96ec00d;
        8'd145: coeff = 53'h0aa13c0955c00c;
        8'd146: coeff = 53'h0a97e6493d800c;
        8'd147: coeff = 53'h0a8ea8c925800c;
        8'd148: coeff = 53'h0a8583490dc00c;
        8'd149: coeff = 53'h0a7c7588f6800c;
        8'd150: coeff = 53'h0a737f08dfc00b;
        8'd151: coeff = 53'h0a6a9f48c9400b;
        8'd152: coeff = 53'h0a61d608b3400b;
        8'd153: coeff = 53'h0a5922c89d800b;
        8'd154: coeff = 53'h0a50854888000b;
        8'd155: coeff = 53'h0a47fd4873000a;
        8'd156: coeff = 53'h0a3f8a485e400a;
        8'd157: coeff = 53'h0a372bc84a000a;
        8'd158: coeff = 53'h0a2ee1c836000a;
        8'd159: coeff = 53'h0a26ac0822400a;
        8'd160: coeff = 53'h0a1e89c80ec00a;
        8'd161: coeff = 53'h0a167b07fbc009;
        8'd162: coeff = 53'h0a0e7f47e8c009;
        8'd163: coeff = 53'h0a069687d64009;
        8'd164: coeff = 53'h09fec047c40009;
        8'd165: coeff = 53'h09f6fc47b20009;
        8'd166: coeff = 53'h09ef4a47a04009;
        8'd167: coeff = 53'h09e7aa078ec009;
        8'd168: coeff = 53'h09e01b477d8009;
        8'd169: coeff = 53'h09d89d876cc008;
        8'd170: coeff = 53'h09d130c75c0008;
        8'd171: coeff = 53'h09c9d5074b8008;
        8'd172: coeff = 53'h09c289473b4008;
        8'd173: coeff = 53'h09bb4e072b4008;
        8'd174: coeff = 53'h09b422c71b8008;
        8'd175: coeff = 53'h09ad07470c0008;
        8'd176: coeff = 53'h09a5fb06fcc008;
        8'd177: coeff = 53'h099efe86edc007;
        8'd178: coeff = 53'h099810c6dec007;
        8'd179: coeff = 53'h09913206d00007;
        8'd180: coeff = 53'h098a6206c18007;
        8'd181: coeff = 53'h0983a046b34007;
        8'd182: coeff = 53'h097ced06a54007;
        8'd183: coeff = 53'h097647c6974007;
        8'd184: coeff = 53'h096fb08689c007;
        8'd185: coeff = 53'h096926c67c4007;
        8'd186: coeff = 53'h0962aa866ec007;
        8'd187: coeff = 53'h095c3bc661c007;
        8'd188: coeff = 53'h0955da0654c006;
        8'd189: coeff = 53'h094f858647c006;
        8'd190: coeff = 53'h09493d863b4006;
        8'd191: coeff = 53'h094302462ec006;
        8'd192: coeff = 53'h093cd3c6228006;
        8'd193: coeff = 53'h0936b146164006;
        8'd194: coeff = 53'h09309b060a4006;
        8'd195: coeff = 53'h092a90c5fe8006;
        8'd196: coeff = 53'h09249245f2c006;
        8'd197: coeff = 53'h091e9f85e74006;
        8'd198: coeff = 53'h0918b885dbc006;
        8'd199: coeff = 53'h0912dcc5d08006;
        8'd200: coeff = 53'h090d0c45c54006;
        8'd201: coeff = 53'h090746c5ba8005;
        8'd202: coeff = 53'h09018c85af8005;
        8'd203: coeff = 53'h08fbdcc5a4c005;
        8'd204: coeff = 53'h08f638059a4005;
        8'd205: coeff = 53'h08f09dc58fc005;
        8'd206: coeff = 53'h08eb0e05858005;
        8'd207: coeff = 53'h08e588857b4005;
        8'd208: coeff = 53'h08e00d45714005;
        8'd209: coeff = 53'h08da9c45674005;
        8'd210: coeff = 53'h08d535055d4005;
        8'd211: coeff = 53'h08cfd78553c005;
        8'd212: coeff = 53'h08ca84054a0005;
        8'd213: coeff = 53'h08c53a05408005;
        8'd214: coeff = 53'h08bff985370005;
        8'd215: coeff = 53'h08bac2452dc005;
        8'd216: coeff = 53'h08b5948524c005;
        8'd217: coeff = 53'h08b06fc51b8005;
        8'd218: coeff = 53'h08ab544512c004;
        8'd219: coeff = 53'h08a6418509c004;
        8'd220: coeff = 53'h08a137c5010004;
        8'd221: coeff = 53'h089c36c4f84004;
        8'd222: coeff = 53'h08973e84efc004;
        8'd223: coeff = 53'h08924ec4e74004;
        8'd224: coeff = 53'h088d6784df0004;
        8'd225: coeff = 53'h08888884d6c004;
        8'd226: coeff = 53'h0883b204ce8004;
        8'd227: coeff = 53'h087ee384c64004;
        8'd228: coeff = 53'h087a1d44be4004;
        8'd229: coeff = 53'h08755ec4b68004;
        8'd230: coeff = 53'h0870a884ae8004;
        8'd231: coeff = 53'h086bfa04a6c004;
        8'd232: coeff = 53'h086753049f0004;
        8'd233: coeff = 53'h0862b404978004;
        8'd234: coeff = 53'h085e1c84900004;
        8'd235: coeff = 53'h08598c84888004;
        8'd236: coeff = 53'h085503c4814004;
        8'd237: coeff = 53'h085082c47a0004;
        8'd238: coeff = 53'h084c08c472c004;
        8'd239: coeff = 53'h084796046bc004;
        8'd240: coeff = 53'h08432a44648004;
        8'd241: coeff = 53'h083ec5c45d8003;
        8'd242: coeff = 53'h083a684456c003;
        8'd243: coeff = 53'h083611844fc003;
        8'd244: coeff = 53'h0831c184490003;
        8'd245: coeff = 53'h082d7884428003;
        8'd246: coeff = 53'h082936043bc003;
        8'd247: coeff = 53'h0824fa44354003;
        8'd248: coeff = 53'h0820c5442ec003;
        8'd249: coeff = 53'h081c9684284003;
        8'd250: coeff = 53'h08186e44220003;
        8'd251: coeff = 53'h08144c441b8003;
        8'd252: coeff = 53'h081030c4154003;
        8'd253: coeff = 53'h080c1b440f4003;
        8'd254: coeff = 53'h08080c04090003;
        8'd255: coeff = 53'h08040304030003;
        default: coeff = 53'd0;
    endcase
end

assign segment = a[19:12];
assign remainder = a[11:0];
assign base_lut = coeff[52:30];
assign drop_lut = coeff[29:14];
assign curve_lut = coeff[13:0];
assign drop_product = {12'd0, drop_lut} * {16'd0, remainder};
assign curve_partial = {12'd0, curve_lut} * {14'd0, remainder};
assign curve_product = {12'd0, curve_partial} * {25'd0, (13'd4096 - {1'b0, remainder})};
assign base_term = {base_lut, {24{1'b0}}};
assign drop_term = {7'd0, drop_product, {12{1'b0}}};
assign curve_term = {{9{1'b0}}, curve_product} << 2;
assign interpolated = base_term - drop_term - curve_term;
assign rounded_interpolated = interpolated + {22'd0, ROUND_BIAS};
assign z = rounded_interpolated[46:25];

endmodule
