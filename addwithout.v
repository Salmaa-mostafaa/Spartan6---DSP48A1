module addwithout(in0,in1,out,opmode);
parameter width=18;
input  [width-1:0] in0,in1;
input  opmode; 
output [width-1:0] out; 

assign out=(opmode) ? in1-(in0) : in1+in0;
    
endmodule