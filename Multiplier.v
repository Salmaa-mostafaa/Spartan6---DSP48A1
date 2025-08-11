module Multiplier(in0,in1,out);
    parameter width=18;
    parameter width_out=36;
    input  [width-1:0] in0,in1;
    output [width_out-1:0] out;
    assign out = in0*in1;
endmodule