module DFFMUX(in,out,clk,rst,enable);
    parameter RSTTYPE="SYNC";
    parameter width=18;
    parameter Reg=0;
    input clk,rst,enable;
    input [width-1:0] in;
    output [width-1:0] out;

   generate
   if (Reg) begin
    if (RSTTYPE=="SYNC") begin
        DFF_Sync #(.width(width)) Sync(in,out,clk,rst,enable);
    end
    else begin
        DFF_Async #(.width(width)) Async(in,out,clk,rst,enable);
    end
    end
    else begin
        assign out=in;
    end
   endgenerate
endmodule