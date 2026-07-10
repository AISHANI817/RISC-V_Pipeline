`include "control5.v"
`include "regs_file5.v"
`include "sign_ext5.v"

module decode_cycle(clk, rst, InstrD, PCD, PCPlus4D, RegWriteW, RDW, ResultW, RegWriteE, ALUSrcE, MemWriteE, ResultSrcE,
    BranchE,  ALUControlE, RD1_E, RD2_E, Imm_Ext_E, RD_E, PCE, PCPlus4E, RS1_E, RS2_E);

    // Declaring I/O
    input clk, rst, RegWriteW;
    input [4:0] RDW;
    input [31:0] InstrD, PCD, PCPlus4D, ResultW;

    output RegWriteE,ALUSrcE,MemWriteE,ResultSrcE,BranchE;
    output [2:0] ALUControlE;
    output [31:0] RD1_E, RD2_E, Imm_Ext_E;
    output [4:0] RS1_E, RS2_E, RD_E;
    output [31:0] PCE, PCPlus4E;

    // Declare Interim Wires
    wire RegWriteD,ALUSrcD,MemWriteD,ResultSrcD,BranchD;
    wire [1:0] ImmSrcD;
    wire [2:0] ALUControlD;
    wire [31:0] RD1_D, RD2_D, Imm_Ext_D;

    // Declaration of Interim Register
    reg RegWriteD_r,ALUSrcD_r,MemWriteD_r,ResultSrcD_r,BranchD_r;
    reg [2:0] ALUControlD_r;
    reg [31:0] RD1_D_r, RD2_D_r, Imm_Ext_D_r;
    reg [4:0] RD_D_r, RS1_D_r, RS2_D_r;
    reg [31:0] PCD_r, PCPlus4D_r;


Control_Unit_Top control_unit(.Op(InstrD[6:0]),.RegWrite(RegWriteD),.ImmSrc(ImmSrcD),.ALUSrc(ALUSrcD),.MemWrite(MemWriteD),.ResultSrc(ResultSrcD),.Branch(BranchD),.funct3(InstrD[14:12]),.funct7(InstrD[31:25]),.ALUControl(ALUControlD));

register register(.clk(clk),.rst(rst), .we(RegWriteW), .a1(InstrD[19:15]),.a2(InstrD[24:20]),.a3(RDW),.wd3(ResultW),.rd1(RD1_D),.rd2(RD2_D));

 sign_ext5 extended(.in(InstrD[31:0]),.imm_ext(Imm_Ext_D),.immsrc(ImmSrcD));

 always @(posedge clk or negedge rst) begin
        if(rst == 1'b0) begin
            RegWriteD_r <= 1'b0;
            ALUSrcD_r <= 1'b0;
            MemWriteD_r <= 1'b0;
            ResultSrcD_r <= 1'b0;
            BranchD_r <= 1'b0;
            ALUControlD_r <= 3'b000;
            RD1_D_r <= 32'h00000000; 
            RD2_D_r <= 32'h00000000; 
            Imm_Ext_D_r <= 32'h00000000;
            RD_D_r <= 5'h00;
            PCD_r <= 32'h00000000; 
            PCPlus4D_r <= 32'h00000000;
            RS1_D_r <= 5'h00;
            RS2_D_r <= 5'h00;
        end
        else begin
            RegWriteD_r <= RegWriteD;
            ALUSrcD_r <= ALUSrcD;
            MemWriteD_r <= MemWriteD;
            ResultSrcD_r <= ResultSrcD;
            BranchD_r <= BranchD;
            ALUControlD_r <= ALUControlD;
            RD1_D_r <= RD1_D; 
            RD2_D_r <= RD2_D; 
            Imm_Ext_D_r <= Imm_Ext_D;
            RD_D_r <= InstrD[11:7];
            PCD_r <= PCD; 
            PCPlus4D_r <= PCPlus4D;
            RS1_D_r <= InstrD[19:15];
            RS2_D_r <= InstrD[24:20];
        end
    end

    // Output asssign statements
    assign RegWriteE = RegWriteD_r;
    assign ALUSrcE = ALUSrcD_r;
    assign MemWriteE = MemWriteD_r;
    assign ResultSrcE = ResultSrcD_r;
    assign BranchE = BranchD_r;
    assign ALUControlE = ALUControlD_r;
    assign RD1_E = RD1_D_r;
    assign RD2_E = RD2_D_r;
    assign Imm_Ext_E = Imm_Ext_D_r;
    assign RD_E = RD_D_r;
    assign PCE = PCD_r;
    assign PCPlus4E = PCPlus4D_r;
    assign RS1_E = RS1_D_r;
    assign RS2_E = RS2_D_r;

endmodule



module tb;

    reg clk, rst;

    reg [31:0] InstrD, PCD, PCPlus4D;
    reg RegWriteW;
    reg [4:0] RDW;
    reg [31:0] ResultW;

    wire RegWriteE, ALUSrcE, MemWriteE, ResultSrcE, BranchE;
    wire [2:0] ALUControlE;
    wire [31:0] RD1_E, RD2_E, Imm_Ext_E;
    wire [4:0] RS1_E, RS2_E, RD_E;
    wire [31:0] PCE, PCPlus4E;

    decode_cycle dut (
        .clk(clk),
        .rst(rst),
        .InstrD(InstrD),
        .PCD(PCD),
        .PCPlus4D(PCPlus4D),
        .RegWriteW(RegWriteW),
        .RDW(RDW),
        .ResultW(ResultW),
        .RegWriteE(RegWriteE),
        .ALUSrcE(ALUSrcE),
        .MemWriteE(MemWriteE),
        .ResultSrcE(ResultSrcE),
        .BranchE(BranchE),
        .ALUControlE(ALUControlE),
        .RD1_E(RD1_E),
        .RD2_E(RD2_E),
        .Imm_Ext_E(Imm_Ext_E),
        .RD_E(RD_E),
        .PCE(PCE),
        .PCPlus4E(PCPlus4E),
        .RS1_E(RS1_E),
        .RS2_E(RS2_E)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 0;

        InstrD = 32'h00000000;
        PCD = 32'h00000000;
        PCPlus4D = 32'h00000000;

        RegWriteW = 0;
        RDW = 5'd0;
        ResultW = 32'h00000000;

        #12;
        rst = 1;

        // Write value 10 into x5
        RegWriteW = 1;
        RDW = 5'd5;
        ResultW = 32'd10;

        @(posedge clk);

        // Write value 20 into x6
        RDW = 5'd6;
        ResultW = 32'd20;

        @(posedge clk);

        RegWriteW = 0;

        // Instruction: add x7, x5, x6
        // rs1 = x5, rs2 = x6, rd = x7
        InstrD = 32'h006283B3;
        PCD = 32'h00000000;
        PCPlus4D = 32'h00000004;

        @(posedge clk);

        #1;

        $display("--------------------------------");
        $display("Decoded Execute Stage Outputs");
        $display("RegWriteE   = %b", RegWriteE);
        $display("ALUSrcE     = %b", ALUSrcE);
        $display("MemWriteE   = %b", MemWriteE);
        $display("ResultSrcE  = %b", ResultSrcE);
        $display("BranchE     = %b", BranchE);
        $display("ALUControlE = %b", ALUControlE);
        $display("RD1_E       = %0d", RD1_E);
        $display("RD2_E       = %0d", RD2_E);
        $display("RD_E        = x%0d", RD_E);
        $display("RS1_E       = x%0d", RS1_E);
        $display("RS2_E       = x%0d", RS2_E);
        $display("PCE         = %h", PCE);
        $display("PCPlus4E    = %h", PCPlus4E);
        $display("--------------------------------");

        if (RS1_E == 5'd5 &&
            RS2_E == 5'd6 &&
            RD_E  == 5'd7 &&
            RD1_E == 32'd10 &&
            RD2_E == 32'd20 &&
            PCE == 32'h00000000 &&
            PCPlus4E == 32'h00000004) begin

            $display("TEST PASSED: Decode cycle is working fine");

        end else begin
            $display("TEST FAILED: Decode output is incorrect");
        end

        #20;
        $finish;
    end

endmodule



