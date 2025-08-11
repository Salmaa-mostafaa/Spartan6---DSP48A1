module dsptb();
parameter A0REG=0, A1REG=1, B0REG=0,  B1REG=1;
parameter CREG=1, DREG=1, MREG=1, PREG=1, CARRYINREG=1, CARRYOUTREG=1, OPMODEREG=1;
parameter CARRYINSEL="OPMODE5";
parameter B_INPUT="DIRECT";
parameter RSTTYPE="SYNC";
parameter INWIDTH=18;
parameter OUTWIDTH=48;
parameter M_WIDTH=36;
parameter OPWIDTH=8;

reg [INWIDTH-1:0] A,B,D,BCIN;
reg [OUTWIDTH-1:0] C,PCIN;
reg [OPWIDTH-1:0] opmode;
reg CEA,CEB,CEC,CED,CECARRYIN,CEM,CEP,CEOPMODE,RSTA,RSTB,RSTC,RSTD,RSTM,RSTOPMODE,RSTP,clk,CARRYIN,RSTCARRYIN;

wire [INWIDTH-1:0] BCOUT;
wire [OUTWIDTH-1:0] PCOUT,P;
wire [M_WIDTH-1:0] M;
wire CARRYOUT,CARRYOUTF;

// Compact DSP instantiation
DSP #(
    .A0REG(A0REG), .A1REG(A1REG), .B0REG(B0REG), .B1REG(B1REG),
    .CREG(CREG), .DREG(DREG), .MREG(MREG), .PREG(PREG),
    .CARRYINREG(CARRYINREG), .CARRYOUTREG(CARRYOUTREG), .OPMODEREG(OPMODEREG),
    .CARRYINSEL(CARRYINSEL), .B_INPUT(B_INPUT), .RSTTYPE(RSTTYPE),
    .INWIDTH(INWIDTH), .OUTWIDTH(OUTWIDTH), .M_WIDTH(M_WIDTH), .OPWIDTH(OPWIDTH)
) DUT (
    .A(A), .B(B), .C(C), .D(D), .BCIN(BCIN), .clk(clk), .opmode(opmode),
    .PCIN(PCIN), .CARRYIN(CARRYIN), .BCOUT(BCOUT), .CARRYOUT(CARRYOUT),
    .CARRYOUTF(CARRYOUTF), .PCOUT(PCOUT), .M(M), .P(P), .CEA(CEA), .CEB(CEB),
    .CEC(CEC), .CED(CED), .CECARRYIN(CECARRYIN), .CEM(CEM), .CEP(CEP),
    .CEOPMODE(CEOPMODE), .RSTA(RSTA), .RSTB(RSTB), .RSTC(RSTC),
    .RSTCARRYIN(RSTCARRYIN), .RSTD(RSTD), .RSTM(RSTM), .RSTOPMODE(RSTOPMODE),
    .RSTP(RSTP)
);
// Clock generation
    initial begin
        clk = 0;
        forever begin
            #1 clk = ~clk;
        end
    end

    initial begin
        //2.1. Verify Reset Operation
        // Reset all modules
        RSTA=1; RSTB=1; RSTC=1; RSTD=1; RSTM=1; RSTOPMODE=1; RSTP=1; RSTCARRYIN=1;
        // Randomize all inputs
        A=$random; B=$random; D=$random; BCIN=$random; C=$random; PCIN=$random;
        opmode=$random; CEA=$random; CEB=$random; CEC=$random; CED=$random;
        CECARRYIN=$random; CEM=$random; CEP=$random; CEOPMODE=$random;
        CARRYIN=$random;
        @(negedge clk);
        // Check all outputs are zero
        if (BCOUT!=0 || PCOUT!=0 || P!=0 || M!=0 || CARRYOUT!=0 || CARRYOUTF!=0) begin
            $display("ERROR in Reset Operation");
            $stop;
        end
        // Deassert resets and enable all clock enables
        RSTA = 0; RSTB = 0; RSTC = 0; RSTD = 0; RSTM = 0; 
        RSTOPMODE = 0; RSTP = 0; RSTCARRYIN = 0;
        CEA = 1; CEB = 1; CEC = 1; CED = 1; CEM = 1; 
        CEP = 1; CEOPMODE = 1; CECARRYIN = 1;
/********************************************************************************************/
        //2.2. Verify DSP Path 1
        opmode=8'b11011101; A=20; B=10; C=350; D=25;
        BCIN=$random; PCIN=$random; CARRYIN=$random;
        repeat(4) @(negedge clk);
        if (BCOUT!='hF || M!='h12C || P!='h32 || PCOUT!='h32 || CARRYOUT!=0 || CARRYOUTF!=0) begin
            $display("ERROR in Path 1");
            $stop;
        end
/********************************************************************************************/
        //2.3. Verify DSP Path 2
        opmode = 8'b00010000; A=20; B=10; C=350; D=25;
        BCIN=$random; PCIN=$random; CARRYIN=$random;
        repeat(3) @(negedge clk);
        if (BCOUT!='h23 || M!='h2BC || P!=0 || PCOUT!=0 || CARRYOUT!=0 || CARRYOUTF!=0) begin
            $display("ERROR in Path 2");
            $stop;
        end
/********************************************************************************************/
        //2.4. Verify DSP Path 3
        opmode = 8'b00001010; A=20; B=10; C=350; D=25;
        BCIN=$random; PCIN=$random; CARRYIN=$random;
        repeat(3) @(negedge clk);
        if (BCOUT!='hA || M!='hC8 || P!=PCOUT || CARRYOUT!=CARRYOUTF) begin
            $display("ERROR in Path 3");
            $stop;
        end
/********************************************************************************************/
        //2.5. Verify DSP Path 4
        opmode = 8'b10100111; A=5; B=6; C=350; D=25; PCIN=3000;
        BCIN=$random; CARRYIN=$random;
        repeat(3) @(negedge clk);
        if (BCOUT!='h6 || M!='h1E || P!='hFE6FFFEC0BB1 || PCOUT!='hFE6FFFEC0BB1 || CARRYOUT!=1 || CARRYOUTF!=1) begin
            $display("ERROR in Path 4");
            $stop;
        end
        $stop;
    end
endmodule