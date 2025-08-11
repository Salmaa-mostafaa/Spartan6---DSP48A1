module mux4 (in0,in1,in2,in3,sel,out);
parameter width=48;
input  [width-1:0] in0,in1,in2,in3;
input  [1:0] sel;
output reg [width-1:0] out;

always @(*) begin
    case (sel)
    2'd0 : out=0;
    2'd1 : out=in1;
    2'd2 : out=in2;
    default  : out=in3;
    endcase
end
    
endmodule