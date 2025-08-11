module Add_Sub(in0,in1,out,opmode,cin,cout);
parameter width=18;
input  [width-1:0] in0,in1;
input  opmode,cin; 
output [width-1:0] out; 
output cout;

assign {cout,out}=(opmode) ? in1-(in0+cin) : in1+in0+cin;
    
endmodule