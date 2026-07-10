`include"data_mem5.v"

module memory_cycle(clk, rst, RegWriteM, MemWriteM, ResultSrcM, RD_M, PCPlus4M, WriteDataM, 
    ALU_ResultM, RegWriteW, ResultSrcW, RD_W, PCPlus4W, ALU_ResultW, ReadDataW);
    
    // Declaration of I/Os
    input clk, rst, RegWriteM, MemWriteM, ResultSrcM;
    input [4:0] RD_M; 
    input [31:0] PCPlus4M, WriteDataM, ALU_ResultM;

    output RegWriteW, ResultSrcW; 
    output [4:0] RD_W;
    output [31:0] PCPlus4W, ALU_ResultW, ReadDataW;

    // Declaration of Interim Wires
    wire [31:0] ReadDataM;

    // Declaration of Interim Registers
    reg RegWriteM_r, ResultSrcM_r;
    reg [4:0] RD_M_r;
    reg [31:0] PCPlus4M_r, ALU_ResultM_r, ReadDataM_r;

    // Declaration of Module Initiation
    data_mem5 dmem (
                        .clk(clk),
                        .rst(rst),
                        .we(MemWriteM),
                        .wd(WriteDataM),
                        .a(ALU_ResultM),
                        .rd(ReadDataM)
                    );

    // Memory Stage Register Logic
    always @(posedge clk or negedge rst) begin
        if (rst == 1'b0) begin
            RegWriteM_r <= 1'b0; 
            ResultSrcM_r <= 1'b0;
            RD_M_r <= 5'h00;
            PCPlus4M_r <= 32'h00000000; 
            ALU_ResultM_r <= 32'h00000000; 
            ReadDataM_r <= 32'h00000000;
        end
        else begin
            RegWriteM_r <= RegWriteM; 
            ResultSrcM_r <= ResultSrcM;
            RD_M_r <= RD_M;
            PCPlus4M_r <= PCPlus4M; 
            ALU_ResultM_r <= ALU_ResultM; 
            ReadDataM_r <= ReadDataM;
        end
    end 

    // Declaration of output assignments
    assign RegWriteW = RegWriteM_r;
    assign ResultSrcW = ResultSrcM_r;
    assign RD_W = RD_M_r;
    assign PCPlus4W = PCPlus4M_r;
    assign ALU_ResultW = ALU_ResultM_r;
    assign ReadDataW = ReadDataM_r;

endmodule


module tb;

    reg clk, rst;

    reg RegWriteM, MemWriteM, ResultSrcM;
    reg [4:0] RD_M;
    reg [31:0] PCPlus4M, WriteDataM, ALU_ResultM;

    wire RegWriteW, ResultSrcW;
    wire [4:0] RD_W;
    wire [31:0] PCPlus4W, ALU_ResultW, ReadDataW;

    memory_cycle dut (
        .clk(clk),
        .rst(rst),
        .RegWriteM(RegWriteM),
        .MemWriteM(MemWriteM),
        .ResultSrcM(ResultSrcM),
        .RD_M(RD_M),
        .PCPlus4M(PCPlus4M),
        .WriteDataM(WriteDataM),
        .ALU_ResultM(ALU_ResultM),
        .RegWriteW(RegWriteW),
        .ResultSrcW(ResultSrcW),
        .RD_W(RD_W),
        .PCPlus4W(PCPlus4W),
        .ALU_ResultW(ALU_ResultW),
        .ReadDataW(ReadDataW)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 0;

        RegWriteM = 0;
        MemWriteM = 0;
        ResultSrcM = 0;
        RD_M = 0;
        PCPlus4M = 0;
        WriteDataM = 0;
        ALU_ResultM = 0;

        #12;
        rst = 1;

        // -----------------------------
        // TEST 1: Store data into memory
        // mem[100] = 55
        // -----------------------------
        MemWriteM = 1;
        RegWriteM = 0;
        ResultSrcM = 0;
        RD_M = 5'd0;
        ALU_ResultM = 32'd100;
        WriteDataM = 32'd55;
        PCPlus4M = 32'h00000004;

        @(posedge clk);
        #1;

        $display("--------------------------------");
        $display("STORE TEST");
        $display("Address     = %0d", ALU_ResultM);
        $display("WriteDataM  = %0d", WriteDataM);
        $display("MemWriteM   = %b", MemWriteM);
        $display("--------------------------------");

        // -----------------------------
        // TEST 2: Load data from memory
        // Read mem[100]
        // -----------------------------
        MemWriteM = 0;
        RegWriteM = 1;
        ResultSrcM = 1;
        RD_M = 5'd10;
        ALU_ResultM = 32'd100;
        WriteDataM = 32'd0;
        PCPlus4M = 32'h00000008;

        @(posedge clk);
        #1;

        $display("--------------------------------");
        $display("LOAD TEST");
        $display("ReadDataW   = %0d", ReadDataW);
        $display("Expected    = 55");
        $display("RD_W        = x%0d", RD_W);
        $display("RegWriteW   = %b", RegWriteW);
        $display("ResultSrcW  = %b", ResultSrcW);

        if (ReadDataW == 32'd55 &&
            RD_W == 5'd10 &&
            RegWriteW == 1'b1 &&
            ResultSrcW == 1'b1)
            $display("PASS: Memory load pipeline working");
        else
            $display("FAIL: Memory load pipeline not working");

        $display("--------------------------------");

        // -----------------------------
        // TEST 3: ALU result pipeline
        // No memory read/write, just pass ALU result
        // -----------------------------
        MemWriteM = 0;
        RegWriteM = 1;
        ResultSrcM = 0;
        RD_M = 5'd12;
        ALU_ResultM = 32'd999;
        WriteDataM = 32'd0;
        PCPlus4M = 32'h0000000C;

        @(posedge clk);
        #1;

        $display("--------------------------------");
        $display("ALU RESULT PIPELINE TEST");
        $display("ALU_ResultW = %0d", ALU_ResultW);
        $display("Expected    = 999");
        $display("RD_W        = x%0d", RD_W);
        $display("PCPlus4W    = %h", PCPlus4W);

        if (ALU_ResultW == 32'd999 &&
            RD_W == 5'd12 &&
            PCPlus4W == 32'h0000000C)
            $display("PASS: M/W pipeline register working");
        else
            $display("FAIL: M/W pipeline register not working");

        $display("--------------------------------");

        #20;
        $finish;
    end

endmodule
