//==============================================================================
// mfu_invsqrt_w8.v
//
// Combinational reciprocal square root approximation corresponding to parameter w = 8.
//==============================================================================


module mfu_invsqrt_w8 (
    input [7:0] a,      // input data, a[7:6] must not be 2'b00, fixed-point format ufix(8,8)
    output [9:0] z      // output data, fixed-point format ufix(10,8)
);

// Local signals/variables
reg [9:0] lut;


// Lookup table for each input a
always @(*) begin
    case (a)
        8'd64: lut = 10'd512;
        8'd65: lut = 10'd508;
        8'd66: lut = 10'd504;
        8'd67: lut = 10'd500;
        8'd68: lut = 10'd497;
        8'd69: lut = 10'd493;
        8'd70: lut = 10'd490;
        8'd71: lut = 10'd486;
        8'd72: lut = 10'd483;
        8'd73: lut = 10'd479;
        8'd74: lut = 10'd476;
        8'd75: lut = 10'd473;
        8'd76: lut = 10'd470;
        8'd77: lut = 10'd467;
        8'd78: lut = 10'd464;
        8'd79: lut = 10'd461;
        8'd80: lut = 10'd458;
        8'd81: lut = 10'd455;
        8'd82: lut = 10'd452;
        8'd83: lut = 10'd450;
        8'd84: lut = 10'd447;
        8'd85: lut = 10'd444;
        8'd86: lut = 10'd442;
        8'd87: lut = 10'd439;
        8'd88: lut = 10'd437;
        8'd89: lut = 10'd434;
        8'd90: lut = 10'd432;
        8'd91: lut = 10'd429;
        8'd92: lut = 10'd427;
        8'd93: lut = 10'd425;
        8'd94: lut = 10'd422;
        8'd95: lut = 10'd420;
        8'd96: lut = 10'd418;
        8'd97: lut = 10'd416;
        8'd98: lut = 10'd414;
        8'd99: lut = 10'd412;
        8'd100: lut = 10'd410;
        8'd101: lut = 10'd408;
        8'd102: lut = 10'd406;
        8'd103: lut = 10'd404;
        8'd104: lut = 10'd402;
        8'd105: lut = 10'd400;
        8'd106: lut = 10'd398;
        8'd107: lut = 10'd396;
        8'd108: lut = 10'd394;
        8'd109: lut = 10'd392;
        8'd110: lut = 10'd391;
        8'd111: lut = 10'd389;
        8'd112: lut = 10'd387;
        8'd113: lut = 10'd385;
        8'd114: lut = 10'd384;
        8'd115: lut = 10'd382;
        8'd116: lut = 10'd380;
        8'd117: lut = 10'd379;
        8'd118: lut = 10'd377;
        8'd119: lut = 10'd375;
        8'd120: lut = 10'd374;
        8'd121: lut = 10'd372;
        8'd122: lut = 10'd371;
        8'd123: lut = 10'd369;
        8'd124: lut = 10'd368;
        8'd125: lut = 10'd366;
        8'd126: lut = 10'd365;
        8'd127: lut = 10'd363;
        8'd128: lut = 10'd362;
        8'd129: lut = 10'd361;
        8'd130: lut = 10'd359;
        8'd131: lut = 10'd358;
        8'd132: lut = 10'd357;
        8'd133: lut = 10'd355;
        8'd134: lut = 10'd354;
        8'd135: lut = 10'd353;
        8'd136: lut = 10'd351;
        8'd137: lut = 10'd350;
        8'd138: lut = 10'd349;
        8'd139: lut = 10'd347;
        8'd140: lut = 10'd346;
        8'd141: lut = 10'd345;
        8'd142: lut = 10'd344;
        8'd143: lut = 10'd343;
        8'd144: lut = 10'd341;
        8'd145: lut = 10'd340;
        8'd146: lut = 10'd339;
        8'd147: lut = 10'd338;
        8'd148: lut = 10'd337;
        8'd149: lut = 10'd336;
        8'd150: lut = 10'd334;
        8'd151: lut = 10'd333;
        8'd152: lut = 10'd332;
        8'd153: lut = 10'd331;
        8'd154: lut = 10'd330;
        8'd155: lut = 10'd329;
        8'd156: lut = 10'd328;
        8'd157: lut = 10'd327;
        8'd158: lut = 10'd326;
        8'd159: lut = 10'd325;
        8'd160: lut = 10'd324;
        8'd161: lut = 10'd323;
        8'd162: lut = 10'd322;
        8'd163: lut = 10'd321;
        8'd164: lut = 10'd320;
        8'd165: lut = 10'd319;
        8'd166: lut = 10'd318;
        8'd167: lut = 10'd317;
        8'd168: lut = 10'd316;
        8'd169: lut = 10'd315;
        8'd170: lut = 10'd314;
        8'd171: lut = 10'd313;
        8'd172: lut = 10'd312;
        8'd173: lut = 10'd311;
        8'd174: lut = 10'd311;
        8'd175: lut = 10'd310;
        8'd176: lut = 10'd309;
        8'd177: lut = 10'd308;
        8'd178: lut = 10'd307;
        8'd179: lut = 10'd306;
        8'd180: lut = 10'd305;
        8'd181: lut = 10'd304;
        8'd182: lut = 10'd304;
        8'd183: lut = 10'd303;
        8'd184: lut = 10'd302;
        8'd185: lut = 10'd301;
        8'd186: lut = 10'd300;
        8'd187: lut = 10'd300;
        8'd188: lut = 10'd299;
        8'd189: lut = 10'd298;
        8'd190: lut = 10'd297;
        8'd191: lut = 10'd296;
        8'd192: lut = 10'd296;
        8'd193: lut = 10'd295;
        8'd194: lut = 10'd294;
        8'd195: lut = 10'd293;
        8'd196: lut = 10'd293;
        8'd197: lut = 10'd292;
        8'd198: lut = 10'd291;
        8'd199: lut = 10'd290;
        8'd200: lut = 10'd290;
        8'd201: lut = 10'd289;
        8'd202: lut = 10'd288;
        8'd203: lut = 10'd287;
        8'd204: lut = 10'd287;
        8'd205: lut = 10'd286;
        8'd206: lut = 10'd285;
        8'd207: lut = 10'd285;
        8'd208: lut = 10'd284;
        8'd209: lut = 10'd283;
        8'd210: lut = 10'd283;
        8'd211: lut = 10'd282;
        8'd212: lut = 10'd281;
        8'd213: lut = 10'd281;
        8'd214: lut = 10'd280;
        8'd215: lut = 10'd279;
        8'd216: lut = 10'd279;
        8'd217: lut = 10'd278;
        8'd218: lut = 10'd277;
        8'd219: lut = 10'd277;
        8'd220: lut = 10'd276;
        8'd221: lut = 10'd276;
        8'd222: lut = 10'd275;
        8'd223: lut = 10'd274;
        8'd224: lut = 10'd274;
        8'd225: lut = 10'd273;
        8'd226: lut = 10'd272;
        8'd227: lut = 10'd272;
        8'd228: lut = 10'd271;
        8'd229: lut = 10'd271;
        8'd230: lut = 10'd270;
        8'd231: lut = 10'd269;
        8'd232: lut = 10'd269;
        8'd233: lut = 10'd268;
        8'd234: lut = 10'd268;
        8'd235: lut = 10'd267;
        8'd236: lut = 10'd267;
        8'd237: lut = 10'd266;
        8'd238: lut = 10'd266;
        8'd239: lut = 10'd265;
        8'd240: lut = 10'd264;
        8'd241: lut = 10'd264;
        8'd242: lut = 10'd263;
        8'd243: lut = 10'd263;
        8'd244: lut = 10'd262;
        8'd245: lut = 10'd262;
        8'd246: lut = 10'd261;
        8'd247: lut = 10'd261;
        8'd248: lut = 10'd260;
        8'd249: lut = 10'd260;
        8'd250: lut = 10'd259;
        8'd251: lut = 10'd259;
        8'd252: lut = 10'd258;
        8'd253: lut = 10'd258;
        8'd254: lut = 10'd257;
        8'd255: lut = 10'd257;
        default: lut = 10'd512;
    endcase
end

assign z = lut;

endmodule
