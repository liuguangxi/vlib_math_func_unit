//==============================================================================
// mfu_sqrt_w8.v
//
// Combinational square root approximation corresponding to parameter w = 8.
//==============================================================================


module mfu_sqrt_w8 (
    input [7:0] a,      // input data, a[7:6] must not be 2'b00, fixed-point format ufix(8,8)
    output [7:0] z      // output data, fixed-point format ufix(8,8)
);

// Local signals/variables
reg [7:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a)
        8'd64: lut = 8'd128;
        8'd65: lut = 8'd129;
        8'd66: lut = 8'd130;
        8'd67: lut = 8'd131;
        8'd68: lut = 8'd132;
        8'd69: lut = 8'd133;
        8'd70: lut = 8'd134;
        8'd71: lut = 8'd135;
        8'd72: lut = 8'd136;
        8'd73: lut = 8'd137;
        8'd74: lut = 8'd138;
        8'd75: lut = 8'd139;
        8'd76: lut = 8'd139;
        8'd77: lut = 8'd140;
        8'd78: lut = 8'd141;
        8'd79: lut = 8'd142;
        8'd80: lut = 8'd143;
        8'd81: lut = 8'd144;
        8'd82: lut = 8'd145;
        8'd83: lut = 8'd146;
        8'd84: lut = 8'd147;
        8'd85: lut = 8'd148;
        8'd86: lut = 8'd148;
        8'd87: lut = 8'd149;
        8'd88: lut = 8'd150;
        8'd89: lut = 8'd151;
        8'd90: lut = 8'd152;
        8'd91: lut = 8'd153;
        8'd92: lut = 8'd153;
        8'd93: lut = 8'd154;
        8'd94: lut = 8'd155;
        8'd95: lut = 8'd156;
        8'd96: lut = 8'd157;
        8'd97: lut = 8'd158;
        8'd98: lut = 8'd158;
        8'd99: lut = 8'd159;
        8'd100: lut = 8'd160;
        8'd101: lut = 8'd161;
        8'd102: lut = 8'd162;
        8'd103: lut = 8'd162;
        8'd104: lut = 8'd163;
        8'd105: lut = 8'd164;
        8'd106: lut = 8'd165;
        8'd107: lut = 8'd166;
        8'd108: lut = 8'd166;
        8'd109: lut = 8'd167;
        8'd110: lut = 8'd168;
        8'd111: lut = 8'd169;
        8'd112: lut = 8'd169;
        8'd113: lut = 8'd170;
        8'd114: lut = 8'd171;
        8'd115: lut = 8'd172;
        8'd116: lut = 8'd172;
        8'd117: lut = 8'd173;
        8'd118: lut = 8'd174;
        8'd119: lut = 8'd175;
        8'd120: lut = 8'd175;
        8'd121: lut = 8'd176;
        8'd122: lut = 8'd177;
        8'd123: lut = 8'd177;
        8'd124: lut = 8'd178;
        8'd125: lut = 8'd179;
        8'd126: lut = 8'd180;
        8'd127: lut = 8'd180;
        8'd128: lut = 8'd181;
        8'd129: lut = 8'd182;
        8'd130: lut = 8'd182;
        8'd131: lut = 8'd183;
        8'd132: lut = 8'd184;
        8'd133: lut = 8'd185;
        8'd134: lut = 8'd185;
        8'd135: lut = 8'd186;
        8'd136: lut = 8'd187;
        8'd137: lut = 8'd187;
        8'd138: lut = 8'd188;
        8'd139: lut = 8'd189;
        8'd140: lut = 8'd189;
        8'd141: lut = 8'd190;
        8'd142: lut = 8'd191;
        8'd143: lut = 8'd191;
        8'd144: lut = 8'd192;
        8'd145: lut = 8'd193;
        8'd146: lut = 8'd193;
        8'd147: lut = 8'd194;
        8'd148: lut = 8'd195;
        8'd149: lut = 8'd195;
        8'd150: lut = 8'd196;
        8'd151: lut = 8'd197;
        8'd152: lut = 8'd197;
        8'd153: lut = 8'd198;
        8'd154: lut = 8'd199;
        8'd155: lut = 8'd199;
        8'd156: lut = 8'd200;
        8'd157: lut = 8'd200;
        8'd158: lut = 8'd201;
        8'd159: lut = 8'd202;
        8'd160: lut = 8'd202;
        8'd161: lut = 8'd203;
        8'd162: lut = 8'd204;
        8'd163: lut = 8'd204;
        8'd164: lut = 8'd205;
        8'd165: lut = 8'd206;
        8'd166: lut = 8'd206;
        8'd167: lut = 8'd207;
        8'd168: lut = 8'd207;
        8'd169: lut = 8'd208;
        8'd170: lut = 8'd209;
        8'd171: lut = 8'd209;
        8'd172: lut = 8'd210;
        8'd173: lut = 8'd210;
        8'd174: lut = 8'd211;
        8'd175: lut = 8'd212;
        8'd176: lut = 8'd212;
        8'd177: lut = 8'd213;
        8'd178: lut = 8'd213;
        8'd179: lut = 8'd214;
        8'd180: lut = 8'd215;
        8'd181: lut = 8'd215;
        8'd182: lut = 8'd216;
        8'd183: lut = 8'd216;
        8'd184: lut = 8'd217;
        8'd185: lut = 8'd218;
        8'd186: lut = 8'd218;
        8'd187: lut = 8'd219;
        8'd188: lut = 8'd219;
        8'd189: lut = 8'd220;
        8'd190: lut = 8'd221;
        8'd191: lut = 8'd221;
        8'd192: lut = 8'd222;
        8'd193: lut = 8'd222;
        8'd194: lut = 8'd223;
        8'd195: lut = 8'd223;
        8'd196: lut = 8'd224;
        8'd197: lut = 8'd225;
        8'd198: lut = 8'd225;
        8'd199: lut = 8'd226;
        8'd200: lut = 8'd226;
        8'd201: lut = 8'd227;
        8'd202: lut = 8'd227;
        8'd203: lut = 8'd228;
        8'd204: lut = 8'd229;
        8'd205: lut = 8'd229;
        8'd206: lut = 8'd230;
        8'd207: lut = 8'd230;
        8'd208: lut = 8'd231;
        8'd209: lut = 8'd231;
        8'd210: lut = 8'd232;
        8'd211: lut = 8'd232;
        8'd212: lut = 8'd233;
        8'd213: lut = 8'd234;
        8'd214: lut = 8'd234;
        8'd215: lut = 8'd235;
        8'd216: lut = 8'd235;
        8'd217: lut = 8'd236;
        8'd218: lut = 8'd236;
        8'd219: lut = 8'd237;
        8'd220: lut = 8'd237;
        8'd221: lut = 8'd238;
        8'd222: lut = 8'd238;
        8'd223: lut = 8'd239;
        8'd224: lut = 8'd239;
        8'd225: lut = 8'd240;
        8'd226: lut = 8'd241;
        8'd227: lut = 8'd241;
        8'd228: lut = 8'd242;
        8'd229: lut = 8'd242;
        8'd230: lut = 8'd243;
        8'd231: lut = 8'd243;
        8'd232: lut = 8'd244;
        8'd233: lut = 8'd244;
        8'd234: lut = 8'd245;
        8'd235: lut = 8'd245;
        8'd236: lut = 8'd246;
        8'd237: lut = 8'd246;
        8'd238: lut = 8'd247;
        8'd239: lut = 8'd247;
        8'd240: lut = 8'd248;
        8'd241: lut = 8'd248;
        8'd242: lut = 8'd249;
        8'd243: lut = 8'd249;
        8'd244: lut = 8'd250;
        8'd245: lut = 8'd250;
        8'd246: lut = 8'd251;
        8'd247: lut = 8'd251;
        8'd248: lut = 8'd252;
        8'd249: lut = 8'd252;
        8'd250: lut = 8'd253;
        8'd251: lut = 8'd253;
        8'd252: lut = 8'd254;
        8'd253: lut = 8'd254;
        8'd254: lut = 8'd255;
        8'd255: lut = 8'd255;
        default: lut = 8'd128;
    endcase
end

assign z = lut;

endmodule
