//==============================================================================
// mfu_sqrt_w16.v
//
// Combinational square root approximation corresponding to parameter w = 16.
//==============================================================================


module mfu_sqrt_w16 (
    input [15:0] a,     // input data, a[15:14] must not be 2'b00, fixed-point format ufix(16,16)
    output [15:0] z     // output data, fixed-point format ufix(16,16)
);

// Local constants
localparam [26:0] ROUND_BIAS = 27'd512;


// Local signals/variables
reg [27:0] coeff;
wire [17:0] base_lut;
wire [9:0] slope_lut;
wire [7:0] segment;
wire [7:0] remainder;
wire [17:0] interp_product;
wire [25:0] base_term;
wire [26:0] interpolated;
wire [26:0] rounded_interpolated;


// Read the base and linear slope coefficients for each segment
always @(*) begin
    case (segment)
        8'd64: coeff = 28'h80003fc;
        8'd65: coeff = 28'h80ff3f4;
        8'd66: coeff = 28'h81fc3ed;
        8'd67: coeff = 28'h82f77e5;
        8'd68: coeff = 28'h83f0bde;
        8'd69: coeff = 28'h84e83d7;
        8'd70: coeff = 28'h85ddbd0;
        8'd71: coeff = 28'h86d1bc9;
        8'd72: coeff = 28'h87c3fc2;
        8'd73: coeff = 28'h88b47bc;
        8'd74: coeff = 28'h89a33b5;
        8'd75: coeff = 28'h8a90baf;
        8'd76: coeff = 28'h8b7c3a9;
        8'd77: coeff = 28'h8c667a3;
        8'd78: coeff = 28'h8d4f39d;
        8'd79: coeff = 28'h8e36397;
        8'd80: coeff = 28'h8f1bf91;
        8'd81: coeff = 28'h900038b;
        8'd82: coeff = 28'h90e2f86;
        8'd83: coeff = 28'h91c4780;
        8'd84: coeff = 28'h92a4b7b;
        8'd85: coeff = 28'h9383776;
        8'd86: coeff = 28'h9460f71;
        8'd87: coeff = 28'h953d36c;
        8'd88: coeff = 28'h9618367;
        8'd89: coeff = 28'h96f1b62;
        8'd90: coeff = 28'h97ca35d;
        8'd91: coeff = 28'h98a1758;
        8'd92: coeff = 28'h9977b54;
        8'd93: coeff = 28'h9a4cb4f;
        8'd94: coeff = 28'h9b2074b;
        8'd95: coeff = 28'h9bf2f46;
        8'd96: coeff = 28'h9cc4b42;
        8'd97: coeff = 28'h9d9533e;
        8'd98: coeff = 28'h9e64739;
        8'd99: coeff = 28'h9f32f35;
        8'd100: coeff = 28'ha000331;
        8'd101: coeff = 28'ha0cc72d;
        8'd102: coeff = 28'ha197b29;
        8'd103: coeff = 28'ha261f25;
        8'd104: coeff = 28'ha32b721;
        8'd105: coeff = 28'ha3f3b1e;
        8'd106: coeff = 28'ha4bb31a;
        8'd107: coeff = 28'ha581716;
        8'd108: coeff = 28'ha647312;
        8'd109: coeff = 28'ha70bb0f;
        8'd110: coeff = 28'ha7cf70b;
        8'd111: coeff = 28'ha892308;
        8'd112: coeff = 28'ha954304;
        8'd113: coeff = 28'haa15301;
        8'd114: coeff = 28'haad56fe;
        8'd115: coeff = 28'hab94efa;
        8'd116: coeff = 28'hac536f7;
        8'd117: coeff = 28'had112f4;
        8'd118: coeff = 28'hadce2f1;
        8'd119: coeff = 28'hae8a2ed;
        8'd120: coeff = 28'haf45aea;
        8'd121: coeff = 28'hb0002e7;
        8'd122: coeff = 28'hb0b9ee4;
        8'd123: coeff = 28'hb172ee1;
        8'd124: coeff = 28'hb22b6de;
        8'd125: coeff = 28'hb2e2edb;
        8'd126: coeff = 28'hb399ad8;
        8'd127: coeff = 28'hb44fad5;
        8'd128: coeff = 28'hb5052d3;
        8'd129: coeff = 28'hb5b9ad0;
        8'd130: coeff = 28'hb66dacd;
        8'd131: coeff = 28'hb720eca;
        8'd132: coeff = 28'hb7d3ac8;
        8'd133: coeff = 28'hb885ac5;
        8'd134: coeff = 28'hb936ec2;
        8'd135: coeff = 28'hb9e76c0;
        8'd136: coeff = 28'hba976bd;
        8'd137: coeff = 28'hbb46abb;
        8'd138: coeff = 28'hbbf52b8;
        8'd139: coeff = 28'hbca36b6;
        8'd140: coeff = 28'hbd50ab3;
        8'd141: coeff = 28'hbdfd6b1;
        8'd142: coeff = 28'hbea9aae;
        8'd143: coeff = 28'hbf552ac;
        8'd144: coeff = 28'hc0002a9;
        8'd145: coeff = 28'hc0aa6a7;
        8'd146: coeff = 28'hc1546a5;
        8'd147: coeff = 28'hc1fd6a3;
        8'd148: coeff = 28'hc2a62a0;
        8'd149: coeff = 28'hc34e29e;
        8'd150: coeff = 28'hc3f5a9c;
        8'd151: coeff = 28'hc49ca9a;
        8'd152: coeff = 28'hc543297;
        8'd153: coeff = 28'hc5e8e95;
        8'd154: coeff = 28'hc68e293;
        8'd155: coeff = 28'hc732e91;
        8'd156: coeff = 28'hc7d728f;
        8'd157: coeff = 28'hc87ae8d;
        8'd158: coeff = 28'hc91e28b;
        8'd159: coeff = 28'hc9c0a89;
        8'd160: coeff = 28'hca62e87;
        8'd161: coeff = 28'hcb04a85;
        8'd162: coeff = 28'hcba5a83;
        8'd163: coeff = 28'hcc46681;
        8'd164: coeff = 28'hcce6a7f;
        8'd165: coeff = 28'hcd8627d;
        8'd166: coeff = 28'hce2567b;
        8'd167: coeff = 28'hcec4279;
        8'd168: coeff = 28'hcf62677;
        8'd169: coeff = 28'hd000275;
        8'd170: coeff = 28'hd09d673;
        8'd171: coeff = 28'hd13a672;
        8'd172: coeff = 28'hd1d6a70;
        8'd173: coeff = 28'hd272a6e;
        8'd174: coeff = 28'hd30e26c;
        8'd175: coeff = 28'hd3a926a;
        8'd176: coeff = 28'hd443a69;
        8'd177: coeff = 28'hd4dde67;
        8'd178: coeff = 28'hd577a65;
        8'd179: coeff = 28'hd610e63;
        8'd180: coeff = 28'hd6a9a62;
        8'd181: coeff = 28'hd742260;
        8'd182: coeff = 28'hd7da25e;
        8'd183: coeff = 28'hd871e5d;
        8'd184: coeff = 28'hd908e5b;
        8'd185: coeff = 28'hd99fa59;
        8'd186: coeff = 28'hda36258;
        8'd187: coeff = 28'hdacc256;
        8'd188: coeff = 28'hdb61a55;
        8'd189: coeff = 28'hdbf6e53;
        8'd190: coeff = 28'hdc8ba52;
        8'd191: coeff = 28'hdd1fe50;
        8'd192: coeff = 28'hddb3e4e;
        8'd193: coeff = 28'hde47a4d;
        8'd194: coeff = 28'hdedae4b;
        8'd195: coeff = 28'hdf6da4a;
        8'd196: coeff = 28'he000248;
        8'd197: coeff = 28'he092247;
        8'd198: coeff = 28'he123e45;
        8'd199: coeff = 28'he1b5644;
        8'd200: coeff = 28'he246643;
        8'd201: coeff = 28'he2d6e41;
        8'd202: coeff = 28'he367240;
        8'd203: coeff = 28'he3f723e;
        8'd204: coeff = 28'he486a3d;
        8'd205: coeff = 28'he515e3b;
        8'd206: coeff = 28'he5a4e3a;
        8'd207: coeff = 28'he633639;
        8'd208: coeff = 28'he6c1637;
        8'd209: coeff = 28'he74f636;
        8'd210: coeff = 28'he7dce35;
        8'd211: coeff = 28'he869e33;
        8'd212: coeff = 28'he8f6e32;
        8'd213: coeff = 28'he983631;
        8'd214: coeff = 28'hea0f62f;
        8'd215: coeff = 28'hea9b62e;
        8'd216: coeff = 28'heb26e2d;
        8'd217: coeff = 28'hebb1e2b;
        8'd218: coeff = 28'hec3ce2a;
        8'd219: coeff = 28'hecc7629;
        8'd220: coeff = 28'hed51a28;
        8'd221: coeff = 28'heddba26;
        8'd222: coeff = 28'hee65225;
        8'd223: coeff = 28'heeee624;
        8'd224: coeff = 28'hef77623;
        8'd225: coeff = 28'hf000222;
        8'd226: coeff = 28'hf088a20;
        8'd227: coeff = 28'hf110a1f;
        8'd228: coeff = 28'hf19861e;
        8'd229: coeff = 28'hf21fe1d;
        8'd230: coeff = 28'hf2a721c;
        8'd231: coeff = 28'hf32de1a;
        8'd232: coeff = 28'hf3b4a19;
        8'd233: coeff = 28'hf43ae18;
        8'd234: coeff = 28'hf4c0e17;
        8'd235: coeff = 28'hf546a16;
        8'd236: coeff = 28'hf5cc215;
        8'd237: coeff = 28'hf651214;
        8'd238: coeff = 28'hf6d6212;
        8'd239: coeff = 28'hf75aa11;
        8'd240: coeff = 28'hf7df210;
        8'd241: coeff = 28'hf86320f;
        8'd242: coeff = 28'hf8e6e0e;
        8'd243: coeff = 28'hf96a60d;
        8'd244: coeff = 28'hf9eda0c;
        8'd245: coeff = 28'hfa70a0b;
        8'd246: coeff = 28'hfaf360a;
        8'd247: coeff = 28'hfb75e09;
        8'd248: coeff = 28'hfbf7e08;
        8'd249: coeff = 28'hfc79e07;
        8'd250: coeff = 28'hfcfba06;
        8'd251: coeff = 28'hfd7ce05;
        8'd252: coeff = 28'hfdfe204;
        8'd253: coeff = 28'hfe7ee03;
        8'd254: coeff = 28'hfeffa02;
        8'd255: coeff = 28'hff7fe01;
        default: coeff = 28'd0;
    endcase
end

assign segment = a[15:8];
assign remainder = a[7:0];
assign base_lut = coeff[27:10];
assign slope_lut = coeff[9:0];
assign interp_product = slope_lut * remainder;
assign base_term = {base_lut, 8'd0};
assign interpolated = {1'b0, base_term} + {9'd0, interp_product};
assign rounded_interpolated = interpolated + ROUND_BIAS;
assign z = rounded_interpolated[25:10];

endmodule
