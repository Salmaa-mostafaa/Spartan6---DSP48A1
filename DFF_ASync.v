module DFF_Async(in,out,clk,rst,enable);
    parameter width=18;
    input  [width-1:0] in;
    input clk,rst,enable;
    output reg [width-1:0] out;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            out<=0;
        end
        else begin
            if (enable) begin
                out<=in;
            end
        end
    end
endmodule