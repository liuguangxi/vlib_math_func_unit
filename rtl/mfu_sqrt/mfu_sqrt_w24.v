//==============================================================================
// mfu_sqrt_w24.v
//
// Combinational square root approximation corresponding to parameter w = 24.
//==============================================================================


module mfu_sqrt_w24 (
    input [23:0] a,     // input data, a[19:18] must not be 2'b00, fixed-point format ufix(24,24)
    output [23:0] z     // output data, fixed-point format ufix(24,24)
);

// Local constants
localparam [59:0] ROUND_BIAS = 60'd8589934592;


// Local signals/variables
reg [51:0] coeff;
wire [25:0] base_coeff;
wire [17:0] delta_coeff;
wire [7:0] curve_coeff;
wire [7:0] segment;
wire [15:0] remainder;
wire [16:0] remainder_complement;
wire [33:0] delta_product;
wire [23:0] curve_rem_product;
wire [40:0] curve_product;
wire [42:0] curve_term;
wire [57:0] base_term;
wire [59:0] delta_term;
wire [59:0] interpolated;
wire [59:0] rounded_interpolated;


// Read quadratic interpolation coefficients for each segment
always @(*) begin
    case (segment)
        8'd64: coeff = 52'h8000003fc08fd;
        8'd65: coeff = 52'h80ff023f437f7;
        8'd66: coeff = 52'h81fc0ffec93f2;
        8'd67: coeff = 52'h82f734be51bec;
        8'd68: coeff = 52'h83f07b7ddcde7;
        8'd69: coeff = 52'h84e7eebd6a7e2;
        8'd70: coeff = 52'h85dd987cfa9dd;
        8'd71: coeff = 52'h86d182bc8d0d9;
        8'd72: coeff = 52'h87c3b6bc21bd4;
        8'd73: coeff = 52'h88b43d7bb8ad0;
        8'd74: coeff = 52'h89a31ffb51bcc;
        8'd75: coeff = 52'h8a9066baeccc8;
        8'd76: coeff = 52'h8b7c19fa89ec4;
        8'd77: coeff = 52'h8c66413a28ec0;
        8'd78: coeff = 52'h8d4ee4b9c9bbc;
        8'd79: coeff = 52'h8e360b796c6b9;
        8'd80: coeff = 52'h8f1bbcf910db5;
        8'd81: coeff = 52'h90000038b6eb2;
        8'd82: coeff = 52'h90e2dbb85eaaf;
        8'd83: coeff = 52'h91c4563807fac;
        8'd84: coeff = 52'h92a475f7b2da9;
        8'd85: coeff = 52'h938341375f3a6;
        8'd86: coeff = 52'h9460bdf70d0a3;
        8'd87: coeff = 52'h953cf1f6bc4a0;
        8'd88: coeff = 52'h9617e2f66ce9d;
        8'd89: coeff = 52'h96f196761ed9b;
        8'd90: coeff = 52'h97ca11b5d2198;
        8'd91: coeff = 52'h98a159b586996;
        8'd92: coeff = 52'h997773f53c493;
        8'd93: coeff = 52'h9a4c64f4f3391;
        8'd94: coeff = 52'h9b2031b4ab48f;
        8'd95: coeff = 52'h9bf2def46488c;
        8'd96: coeff = 52'h9cc470f41ed8a;
        8'd97: coeff = 52'h9d94ec33da488;
        8'd98: coeff = 52'h9e6454f396b86;
        8'd99: coeff = 52'h9f32afb354284;
        8'd100: coeff = 52'ha000003312a82;
        8'd101: coeff = 52'ha0cc4ab2d2080;
        8'd102: coeff = 52'ha19792b29277e;
        8'd103: coeff = 52'ha261dc3253b7c;
        8'd104: coeff = 52'ha32b2b3215f7b;
        8'd105: coeff = 52'ha3f382f1d9079;
        8'd106: coeff = 52'ha4bae6f19cf77;
        8'd107: coeff = 52'ha5815ab161c76;
        8'd108: coeff = 52'ha646e1b127674;
        8'd109: coeff = 52'ha70b7ef0edc72;
        8'd110: coeff = 52'ha7cf35f0b4f71;
        8'd111: coeff = 52'ha89209f07cf6f;
        8'd112: coeff = 52'ha953fd7045a6e;
        8'd113: coeff = 52'haa1513f00f16c;
        8'd114: coeff = 52'haad5502fd936b;
        8'd115: coeff = 52'hab94b4efa416a;
        8'd116: coeff = 52'hac53456f6fa68;
        8'd117: coeff = 52'had1103af3bd67;
        8'd118: coeff = 52'hadcdf32f08b66;
        8'd119: coeff = 52'hae8a15eed6364;
        8'd120: coeff = 52'haf456eaea4663;
        8'd121: coeff = 52'hb000002e73262;
        8'd122: coeff = 52'hb0b9ccae42861;
        8'd123: coeff = 52'hb172d6ae12760;
        8'd124: coeff = 52'hb22b206de305e;
        8'd125: coeff = 52'hb2e2ac2db415d;
        8'd126: coeff = 52'hb3997cad85c5c;
        8'd127: coeff = 52'hb44f93ad57f5b;
        8'd128: coeff = 52'hb504f36d2ab5a;
        8'd129: coeff = 52'hb5b99e2cfdf59;
        8'd130: coeff = 52'hb66d95ecd1c58;
        8'd131: coeff = 52'hb720dceca6157;
        8'd132: coeff = 52'hb7d3752c7ad56;
        8'd133: coeff = 52'hb885606c50255;
        8'd134: coeff = 52'hb936a0ec25e54;
        8'd135: coeff = 52'hb9e7386bfc153;
        8'd136: coeff = 52'hba9728abd2c52;
        8'd137: coeff = 52'hbb4673aba9e51;
        8'd138: coeff = 52'hbbf51b2b81750;
        8'd139: coeff = 52'hbca320eb59750;
        8'd140: coeff = 52'hbd5086ab31e4f;
        8'd141: coeff = 52'hbdfd4e6b0ac4e;
        8'd142: coeff = 52'hbea9796ae404d;
        8'd143: coeff = 52'hbf55096abdb4c;
        8'd144: coeff = 52'hc000002a97c4b;
        8'd145: coeff = 52'hc0aa5f2a7244b;
        8'd146: coeff = 52'hc154282a4d14a;
        8'd147: coeff = 52'hc1fd5c6a28549;
        8'd148: coeff = 52'hc2a5fdaa03f48;
        8'd149: coeff = 52'hc34e0d69dfe48;
        8'd150: coeff = 52'hc3f58ce9bc347;
        8'd151: coeff = 52'hc49c7da998e46;
        8'd152: coeff = 52'hc542e16975f46;
        8'd153: coeff = 52'hc5e8b8e953545;
        8'd154: coeff = 52'hc68e062931044;
        8'd155: coeff = 52'hc732ca290f044;
        8'd156: coeff = 52'hc7d70628ed643;
        8'd157: coeff = 52'hc87abba8cc142;
        8'd158: coeff = 52'hc91dec28ab142;
        8'd159: coeff = 52'hc9c098688a641;
        8'd160: coeff = 52'hca62c1e86a040;
        8'd161: coeff = 52'hcb046a2849f40;
        8'd162: coeff = 52'hcba591a82a23f;
        8'd163: coeff = 52'hcc463a680aa3f;
        8'd164: coeff = 52'hcce664e7eb73e;
        8'd165: coeff = 52'hcd8612a7cc83e;
        8'd166: coeff = 52'hce2544e7ade3d;
        8'd167: coeff = 52'hcec3fc678f83c;
        8'd168: coeff = 52'hcf623a677173c;
        8'd169: coeff = 52'hd00000275393b;
        8'd170: coeff = 52'hd09d4e673603b;
        8'd171: coeff = 52'hd13a26a718b3a;
        8'd172: coeff = 52'hd1d68966fbb3a;
        8'd173: coeff = 52'hd2727826dee39;
        8'd174: coeff = 52'hd30df3a6c2539;
        8'd175: coeff = 52'hd3a8fce6a6038;
        8'd176: coeff = 52'hd44394a689f38;
        8'd177: coeff = 52'hd4ddbc666e237;
        8'd178: coeff = 52'hd57774e652837;
        8'd179: coeff = 52'hd610bee637237;
        8'd180: coeff = 52'hd6a99b661c036;
        8'd181: coeff = 52'hd7420b6601136;
        8'd182: coeff = 52'hd7da0fe5e6635;
        8'd183: coeff = 52'hd871a965cbf35;
        8'd184: coeff = 52'hd908d925b1b34;
        8'd185: coeff = 52'hd99f9fa597a34;
        8'd186: coeff = 52'hda35fe257dd33;
        8'd187: coeff = 52'hdacbf56564233;
        8'd188: coeff = 52'hdb6185e54ac33;
        8'd189: coeff = 52'hdbf6b0e531832;
        8'd190: coeff = 52'hdc8b76e518832;
        8'd191: coeff = 52'hdd1fd8e4ffa31;
        8'd192: coeff = 52'hddb3d764e7031;
        8'd193: coeff = 52'hde477364ce931;
        8'd194: coeff = 52'hdedaade4b6530;
        8'd195: coeff = 52'hdf6d87249e430;
        8'd196: coeff = 52'he000002486630;
        8'd197: coeff = 52'he09219a46eb2f;
        8'd198: coeff = 52'he123d4645722f;
        8'd199: coeff = 52'he1b530e43fd2f;
        8'd200: coeff = 52'he246302428a2e;
        8'd201: coeff = 52'he2d6d2a411a2e;
        8'd202: coeff = 52'he3671923fad2d;
        8'd203: coeff = 52'he3f70463e422d;
        8'd204: coeff = 52'he4869523cdb2d;
        8'd205: coeff = 52'he515cba3b752c;
        8'd206: coeff = 52'he5a4a8e3a132c;
        8'd207: coeff = 52'he6332da38b32c;
        8'd208: coeff = 52'he6c15a637552c;
        8'd209: coeff = 52'he74f2fa35fa2b;
        8'd210: coeff = 52'he7dcade34a12b;
        8'd211: coeff = 52'he869d66334b2b;
        8'd212: coeff = 52'he8f6a9231f82a;
        8'd213: coeff = 52'he98327230a62a;
        8'd214: coeff = 52'hea0f50a2f572a;
        8'd215: coeff = 52'hea9b2662e0b29;
        8'd216: coeff = 52'heb26a922cc029;
        8'd217: coeff = 52'hebb1d922b7829;
        8'd218: coeff = 52'hec3cb722a3329;
        8'd219: coeff = 52'hecc743e28ef28;
        8'd220: coeff = 52'hed517fa27ae28;
        8'd221: coeff = 52'heddb6b2266e28;
        8'd222: coeff = 52'hee6506a253127;
        8'd223: coeff = 52'heeee53223f727;
        8'd224: coeff = 52'hef7750a22be27;
        8'd225: coeff = 52'hf000002218727;
        8'd226: coeff = 52'hf08861e205326;
        8'd227: coeff = 52'hf11076a1f2026;
        8'd228: coeff = 52'hf1983ea1def26;
        8'd229: coeff = 52'hf21fba61cc126;
        8'd230: coeff = 52'hf2a6eaa1b9425;
        8'd231: coeff = 52'hf32dcfa1a6925;
        8'd232: coeff = 52'hf3b469e194125;
        8'd233: coeff = 52'hf43aba2181a25;
        8'd234: coeff = 52'hf4c0c0a16f525;
        8'd235: coeff = 52'hf5467de15d224;
        8'd236: coeff = 52'hf5cbf2614b124;
        8'd237: coeff = 52'hf6511e6139124;
        8'd238: coeff = 52'hf6d602e127424;
        8'd239: coeff = 52'hf75a9fa115823;
        8'd240: coeff = 52'hf7def5a103e23;
        8'd241: coeff = 52'hf8630520f2623;
        8'd242: coeff = 52'hf8e6cea0e0f23;
        8'd243: coeff = 52'hf96a5260cfa22;
        8'd244: coeff = 52'hf9ed90e0be722;
        8'd245: coeff = 52'hfa708aa0ad622;
        8'd246: coeff = 52'hfaf340209c622;
        8'd247: coeff = 52'hfb75b1a08b822;
        8'd248: coeff = 52'hfbf7df607ab21;
        8'd249: coeff = 52'hfc79ca606a021;
        8'd250: coeff = 52'hfcfb726059721;
        8'd251: coeff = 52'hfd7cd82048f21;
        8'd252: coeff = 52'hfdfdfc2038921;
        8'd253: coeff = 52'hfe7ede6028520;
        8'd254: coeff = 52'hfeff7fa018220;
        8'd255: coeff = 52'hff7fe02008020;
        default: coeff = 52'd0;
    endcase
end

assign segment = a[23:16];
assign remainder = a[15:0];
assign remainder_complement = 17'd65536 - {1'b0, remainder};
assign base_coeff = coeff[51:26];
assign delta_coeff = coeff[25:8];
assign curve_coeff = coeff[7:0];
assign delta_product = delta_coeff * remainder;
assign curve_rem_product = curve_coeff * remainder;
assign curve_product = curve_rem_product * remainder_complement;
assign curve_term = {curve_product, 2'd0};
assign base_term = {base_coeff, 32'd0};
assign delta_term = {10'd0, delta_product, 16'd0};
assign interpolated = {2'd0, base_term} + delta_term + {17'd0, curve_term};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[57:34];

endmodule
