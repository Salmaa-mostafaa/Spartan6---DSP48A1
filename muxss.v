module muxss(in0,in1,sel,out);
parameter width=18;
input [width-1:0] in0,in1;
input sel;
output reg [width-1:0] out;

always @(*) begin
    if (sel) begin
        out=in1;
    end
    else begin
        out=in0;
    end
end
endmodule