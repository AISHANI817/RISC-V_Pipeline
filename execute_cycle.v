`include "mux5_3_by_1.v"
`include "mux5.v"
`include "alu5.v"
`include "pc_adder5.v"

module execute_cycle(clk, rst, RegWriteE, ALUSrcE, MemWriteE, ResultSrcE, BranchE, ALUControlE, 
    RD1_E, RD2_E, Imm_Ext_E, RD_E, PCE, PCPlus4E, PCSrcE, PCTargetE, RegWriteM, MemWriteM, ResultSrcM, RD_M, PCPlus4M, WriteDataM, ALU_ResultM, ResultW, ForwardA_E, ForwardB_E);

    // Declaration I/Os
    input clk, rst, RegWriteE,ALUSrcE,MemWriteE,ResultSrcE,BranchE;
    input [2:0] ALUControlE;
    input [31:0] RD1_E, RD2_E, Imm_Ext_E;
    input [4:0] RD_E;
    input [31:0] PCE, PCPlus4E;
    input [31:0] ResultW;
    input [1:0] ForwardA_E, ForwardB_E;

    output PCSrcE, RegWriteM, MemWriteM, ResultSrcM;
    output [4:0] RD_M; 
    output [31:0] PCPlus4M, WriteDataM, ALU_ResultM;
    output [31:0] PCTargetE;

    // Declaration of Interim Wires
    wire [31:0] Src_A, Src_B_interim, Src_B;
    wire [31:0] ResultE;
    wire ZeroE;

    // Declaration of Register
    reg RegWriteE_r, MemWriteE_r, ResultSrcE_r;
    reg [4:0] RD_E_r;
    reg [31:0] PCPlus4E_r, RD2_E_r, ResultE_r;

    // Declaration of Modules
    // 3 by 1 Mux for Source A
    mux5_3_by_1 srca_mux(
                        .a(RD1_E),
                        .b(ResultW),
                        .c(ALU_ResultM),
                        .s(ForwardA_E),
                        .d(Src_A)
                        );

    // 3 by 1 Mux for Source B
    mux5_3_by_1 srcb_mux(
                        .a(RD2_E),
                        .b(ResultW),
                        .c(ALU_ResultM),
                        .s(ForwardB_E),
                        .d(Src_B_interim)
                        );
    // ALU Src Mux
    mux5 alu_src_mux(
            .a(Src_B_interim),
            .b(Imm_Ext_E),
            .s(ALUSrcE),
            .c(Src_B)
            );

    // ALU Unit
    alu5 alu(
            .a(Src_A),
            .b(Src_B),
            .res(ResultE),
            .alucontrol(ALUControlE),
            .v(),
            .c(),
            .z(ZeroE),
            .n()
            );

    // Adder
    pc4_5 branch_adder(
            .a(PCE),
            .b(Imm_Ext_E),
            .c(PCTargetE)
            );

    // Register Logic
    always @(posedge clk or negedge rst) begin
        if(rst == 1'b0) begin
            RegWriteE_r <= 1'b0; 
            MemWriteE_r <= 1'b0; 
            ResultSrcE_r <= 1'b0;
            RD_E_r <= 5'h00;
            PCPlus4E_r <= 32'h00000000; 
            RD2_E_r <= 32'h00000000; 
            ResultE_r <= 32'h00000000;
        end
        else begin
            RegWriteE_r <= RegWriteE; 
            MemWriteE_r <= MemWriteE; 
            ResultSrcE_r <= ResultSrcE;
            RD_E_r <= RD_E;
            PCPlus4E_r <= PCPlus4E; 
            RD2_E_r <= Src_B_interim; 
            ResultE_r <= ResultE;
        end
    end

    // Output Assignments
    assign PCSrcE = ZeroE &  BranchE;
    assign RegWriteM = RegWriteE_r;
    assign MemWriteM = MemWriteE_r;
    assign ResultSrcM = ResultSrcE_r;
    assign RD_M = RD_E_r;
    assign PCPlus4M = PCPlus4E_r;
    assign WriteDataM = RD2_E_r;
    assign ALU_ResultM = ResultE_r;

endmodule

module tb;

    reg clk, rst;

    reg RegWriteE, ALUSrcE, MemWriteE, ResultSrcE, BranchE;
    reg [2:0] ALUControlE;
    reg [31:0] RD1_E, RD2_E, Imm_Ext_E;
    reg [4:0] RD_E;
    reg [31:0] PCE, PCPlus4E;
    reg [31:0] ResultW;
    reg [1:0] ForwardA_E, ForwardB_E;

    wire PCSrcE;
    wire RegWriteM, MemWriteM, ResultSrcM;
    wire [4:0] RD_M;
    wire [31:0] PCPlus4M, WriteDataM, ALU_ResultM;
    wire [31:0] PCTargetE;

    execute_cycle dut (
        .clk(clk),
        .rst(rst),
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
        .PCSrcE(PCSrcE),
        .PCTargetE(PCTargetE),
        .RegWriteM(RegWriteM),
        .MemWriteM(MemWriteM),
        .ResultSrcM(ResultSrcM),
        .RD_M(RD_M),
        .PCPlus4M(PCPlus4M),
        .WriteDataM(WriteDataM),
        .ALU_ResultM(ALU_ResultM),
        .ResultW(ResultW),
        .ForwardA_E(ForwardA_E),
        .ForwardB_E(ForwardB_E)
    );

    always #5 clk = ~clk;

    task check_result;
        input [31:0] expected;
        input [80*8:1] name;
        begin
            @(posedge clk);
            #1;

            $display("--------------------------------");
            $display("Test: %s", name);
            $display("ALU_ResultM = %0d", ALU_ResultM);
            $display("Expected    = %0d", expected);
            $display("RD_M        = x%0d", RD_M);
            $display("WriteDataM  = %0d", WriteDataM);
            $display("PCPlus4M    = %h", PCPlus4M);

            if (ALU_ResultM == expected)
                $display("PASS");
            else
                $display("FAIL");

            $display("--------------------------------");
        end
    endtask

    initial begin
        clk = 0;
        rst = 0;

        RegWriteE = 0;
        ALUSrcE = 0;
        MemWriteE = 0;
        ResultSrcE = 0;
        BranchE = 0;
        ALUControlE = 3'b000;

        RD1_E = 0;
        RD2_E = 0;
        Imm_Ext_E = 0;
        RD_E = 0;
        PCE = 0;
        PCPlus4E = 0;
        ResultW = 0;

        ForwardA_E = 2'b00;
        ForwardB_E = 2'b00;

        #12;
        rst = 1;

        // ADD test: 10 + 20 = 30
        RegWriteE = 1;
        MemWriteE = 0;
        ResultSrcE = 0;
        BranchE = 0;
        ALUSrcE = 0;
        ALUControlE = 3'b000;
        RD1_E = 32'd10;
        RD2_E = 32'd20;
        RD_E = 5'd5;
        PCE = 32'h00000000;
        PCPlus4E = 32'h00000004;
        check_result(32'd30, "ADD");

        // SUB test: 50 - 20 = 30
        ALUControlE = 3'b001;
        RD1_E = 32'd50;
        RD2_E = 32'd20;
        RD_E = 5'd6;
        PCPlus4E = 32'h00000008;
        check_result(32'd30, "SUB");

        // AND test: 1100 & 1010 = 1000
        ALUControlE = 3'b010;
        RD1_E = 32'b1100;
        RD2_E = 32'b1010;
        RD_E = 5'd7;
        PCPlus4E = 32'h0000000C;
        check_result(32'b1000, "AND");

        // OR test: 1100 | 1010 = 1110
        ALUControlE = 3'b011;
        RD1_E = 32'b1100;
        RD2_E = 32'b1010;
        RD_E = 5'd8;
        PCPlus4E = 32'h00000010;
        check_result(32'b1110, "OR");

        // SLT test: 5 < 10 = 1
        ALUControlE = 3'b101;
        RD1_E = 32'd5;
        RD2_E = 32'd10;
        RD_E = 5'd9;
        PCPlus4E = 32'h00000014;
        check_result(32'd1, "SLT");

        // Immediate test: 15 + 100 = 115
        ALUSrcE = 1;
        ALUControlE = 3'b000;
        RD1_E = 32'd15;
        RD2_E = 32'd999;       // ignored because ALUSrcE = 1
        Imm_Ext_E = 32'd100;
        RD_E = 5'd10;
        PCPlus4E = 32'h00000018;
        check_result(32'd115, "ADDI / Immediate ALU Src");

        // Branch target test
        PCE = 32'h00000020;
        Imm_Ext_E = 32'h00000010;
        #1;
        $display("--------------------------------");
        $display("Branch Target Test");
        $display("PCTargetE = %h", PCTargetE);
        $display("Expected  = 00000030");

        if (PCTargetE == 32'h00000030)
            $display("PASS");
        else
            $display("FAIL");
        $display("--------------------------------");

        // Branch taken test: ZeroE = 1 and BranchE = 1
        BranchE = 1;
        ALUSrcE = 0;
        ALUControlE = 3'b001;   // SUB
        RD1_E = 32'd25;
        RD2_E = 32'd25;

        #1;
        $display("--------------------------------");
        $display("Branch PCSrcE Test");
        $display("PCSrcE = %b", PCSrcE);
        $display("Expected = 1");

        if (PCSrcE == 1'b1)
            $display("PASS");
        else
            $display("FAIL");
        $display("--------------------------------");

        #20;
        $finish;
    end

endmodule
