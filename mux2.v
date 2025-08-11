module mux2(in0,in1,out);
parameter width=18;
parameter sel="DIRECT";
input [width-1:0] in0,in1;
output reg [width-1:0] out;

always @(*) begin
    if (sel=="DIRECT" || sel=="OPMODE5") begin
        out=in1;
    end
    else if (sel=="CASCADE" || sel=="CARRYIN") begin
        out=in0;
    end
end
endmodule