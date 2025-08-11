module DSP(A,B,C,D,BCIN,clk,opmode,PCIN,CARRYIN,BCOUT,CARRYOUT,CARRYOUTF,PCOUT,M,P,CEA,CEB,CEC,CED,CECARRYIN,CEM,CEP,CEOPMODE,RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP);

parameter A0REG=0, A1REG=1, B0REG=0,  B1REG=1;
parameter CREG=1, DREG=1, MREG=1, PREG=1, CARRYINREG=1, CARRYOUTREG=1, OPMODEREG=1;
parameter CARRYINSEL="OPMODE5";
parameter B_INPUT="DIRECT";
parameter RSTTYPE="SYNC";
parameter INWIDTH=18;
parameter OUTWIDTH=48;
parameter M_WIDTH=36;
parameter OPWIDTH=8;

input [INWIDTH-1:0] A,B,D,BCIN;
input [OUTWIDTH-1:0] C,PCIN;
input [OPWIDTH-1:0] opmode;
input CEA,CEB,CEC,CED,CECARRYIN,CEM,CEP,CEOPMODE,RSTA,RSTB,RSTC,RSTD,RSTM,RSTOPMODE,RSTP,clk,CARRYIN,RSTCARRYIN;

output  [INWIDTH-1:0] BCOUT;
output  [OUTWIDTH-1:0] PCOUT,P;
output  [M_WIDTH-1:0] M;
output  CARRYOUT,CARRYOUTF;

//internal wire
wire [INWIDTH-1:0]  MUXD,MUXA0,B1,MUXB0,OUTPRE,OUTMUXPRE,B1_r,MUXA1;
wire [OUTWIDTH-1:0] MUXC,OUTX,OUTZ,POSTOUT;
wire [OPWIDTH-1:0] MUXOP;
wire [M_WIDTH-1:0] OUTMULT,M_R;
wire carry,CIN,CYOO,carry_o;

//***********************************************************************************//
DFFMUX #(.RSTTYPE(RSTTYPE), .width(INWIDTH), .Reg(DREG)) DFFD(D,MUXD,clk,RSTD,CED); //MUXD
DFFMUX #(.RSTTYPE(RSTTYPE), .width(INWIDTH), .Reg(A0REG)) DFFA0(A,MUXA0,clk,RSTA,CEA); //muxa0
DFFMUX #(.RSTTYPE(RSTTYPE), .width(OUTWIDTH), .Reg(CREG)) DFFC(C,MUXC,clk,RSTC,CEC); //MUXC
mux2 #(.width(INWIDTH), .sel(B_INPUT)) MUXB (BCIN,B,B1); //b1
DFFMUX #(.RSTTYPE(RSTTYPE), .width(INWIDTH), .Reg(B0REG)) DFFB0(B1,MUXB0,clk,RSTB,CEB); //MUXB0
DFFMUX #(.RSTTYPE(RSTTYPE), .width(OPWIDTH), .Reg(OPMODEREG)) DFFOP (opmode,MUXOP,clk,RSTOPMODE,CEOPMODE); //MUXOP
//************************************************************************************//
addwithout #(.width(INWIDTH)) PREADD (MUXB0,MUXD,OUTPRE,MUXOP[6]); //outpre
muxss #(.width(INWIDTH)) MUXPRE (MUXB0,OUTPRE,MUXOP[4],OUTMUXPRE); //OUTMUXPRE
DFFMUX #(.RSTTYPE(RSTTYPE), .width(INWIDTH), .Reg(B1REG)) DFFB1 (OUTMUXPRE,B1_r,clk,RSTB,CEB); //b1_r=BCOUT
assign BCOUT=B1_r;
DFFMUX #(.RSTTYPE(RSTTYPE), .width(INWIDTH), .Reg(A1REG)) DFFA1 (MUXA0,MUXA1,clk,RSTA,CEA); //MUXA1
Multiplier #(.width(INWIDTH), .width_out(M_WIDTH)) Mult (B1_r,MUXA1,OUTMULT); //outmult
DFFMUX #(.RSTTYPE(RSTTYPE), .width(M_WIDTH), .Reg(MREG)) DFFM (OUTMULT,M_R,clk,RSTM,CEM); //M_R
assign M=M_R;
//************************************************************************************//
mux2 #(.width(1), .sel(CARRYINSEL)) MUXCYII (CARRYIN,MUXOP[5],carry); //carry
DFFMUX #(.RSTTYPE(RSTTYPE), .width(1), .Reg(CARRYINREG)) DFFCYI (carry,CIN,clk,RSTCARRYIN,CECARRYIN); //CIN
mux4 #(.width(OUTWIDTH)) MUXZ (48'b0,PCIN,P,MUXC,MUXOP[3:2],OUTZ); //OUTZ
mux4 #(.width(OUTWIDTH)) MUXX (48'b0,{12'b0,M_R},P,{MUXD[11:0],MUXA1,B1_r},MUXOP[1:0],OUTX); //OUTX
Add_Sub #(.width(OUTWIDTH)) POSTADD (OUTX,OUTZ,POSTOUT,MUXOP[7],CIN,CYOO); //POSTOUT
DFFMUX #(.RSTTYPE(RSTTYPE), .width(1), .Reg(CARRYOUTREG)) DFFCRR (CYOO,carry_o,clk,RSTCARRYIN,CECARRYIN); //carry_o
assign CARRYOUT=carry_o;
assign CARRYOUTF=CARRYOUT;
DFFMUX #(.RSTTYPE(RSTTYPE), .width(OUTWIDTH), .Reg(PREG)) DFFP (POSTOUT,P,clk,RSTP,CEP);
assign PCOUT=P;

endmodule