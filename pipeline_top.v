`include "fetch_cycle.v"
`include "decode_cycle.v"
`include "execute_cycle.v"
`include "memory_cycle.v"
`include "writeback_cycle.v"    
`include "hazard_unit.v"


module Pipeline_top(clk, rst);

    // Declaration of I/O
    input clk, rst;

    // Declaration of Interim Wires
    wire PCSrcE, RegWriteW, RegWriteE, ALUSrcE, MemWriteE, ResultSrcE, BranchE, RegWriteM, MemWriteM, ResultSrcM, ResultSrcW;
    wire [2:0] ALUControlE;
    wire [4:0] RD_E, RD_M, RDW;
    wire [31:0] PCTargetE, InstrD, PCD, PCPlus4D, ResultW, RD1_E, RD2_E, Imm_Ext_E, PCE, PCPlus4E, PCPlus4M, WriteDataM, ALU_ResultM;
    wire [31:0] PCPlus4W, ALU_ResultW, ReadDataW;
    wire [4:0] RS1_E, RS2_E;
    wire [1:0] ForwardBE, ForwardAE;
  // assign ForwardAE = 2'b00;
//assign ForwardBE = 2'b00; 

    // Module Initiation
    // Fetch Stage
    fetch_cycle Fetch(
                        .clk(clk), 
                        .rst(rst), 
                        .pcsrc_e(PCSrcE), 
                        .pctarget_e(PCTargetE), 
                        .instrd(InstrD), 
                        .pcd(PCD), 
                        .pcplus4d(PCPlus4D)
                    );

    // Decode Stage
    decode_cycle Decode(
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

    // Execute Stage
    execute_cycle Execute (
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
                        .ForwardA_E(ForwardAE),
                        .ForwardB_E(ForwardBE)
                    );
    
    // Memory Stage
    memory_cycle Memory (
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
                        .RD_W(RDW), 
                        .PCPlus4W(PCPlus4W), 
                        .ALU_ResultW(ALU_ResultW), 
                        .ReadDataW(ReadDataW)
                    );

    // Write Back Stage
    writeback_cycle WriteBack (
                        .clk(clk), 
                        .rst(rst), 
                        .ResultSrcW(ResultSrcW), 
                        .PCPlus4W(PCPlus4W), 
                        .ALU_ResultW(ALU_ResultW), 
                        .ReadDataW(ReadDataW), 
                        .ResultW(ResultW)
                    );

    // Hazard Unit
   hazard_unit hazard_unit(
                        .rst(rst), 
                        .RegWriteM(RegWriteM), 
                        .RegWriteW(RegWriteW), 
                        .RD_M(RD_M), 
                        .RD_W(RDW), 
                        .Rs1_E(RS1_E), 
                        .Rs2_E(RS2_E), 
                        .ForwardAE(ForwardAE), 
                        .ForwardBE(ForwardBE)
                        ); 
endmodule

module tb();

    reg clk = 0;
    reg rst;

    reg [31:0] check_reg [0:31];
    integer i;
    integer fail_count;

    always #50 clk = ~clk;

    Pipeline_top dut (
        .clk(clk),
        .rst(rst)
    );

    initial begin
        for (i = 0; i < 32; i = i + 1)
            check_reg[i] = 32'd0;

        fail_count = 0;
    end

    // Sample writeback on negative edge, after DUT signals are stable
    always @(negedge clk) begin
        $display("[%0t] WB: rst=%b RegWriteW=%b RDW=%0d ResultW=%h",
                 $time, rst, dut.RegWriteW, dut.RDW, dut.ResultW);

        if (rst && dut.RegWriteW && dut.RDW != 5'd0) begin
            check_reg[dut.RDW] = dut.ResultW;
            $display("[%0t] WRITEBACK CAPTURED: x%0d <= %0d",
                     $time, dut.RDW, dut.ResultW);
        end
    end

    initial begin
        rst = 1'b0;

        // Keep reset active for few clocks
        repeat(3) @(posedge clk);

        // Release reset away from positive edge
        @(negedge clk);
        rst = 1'b1;

        // Let pipeline run
        repeat(25) @(posedge clk);

        $display("------------- FINAL REGISTER CHECK -------------");
        $display("x5  = %0d", check_reg[5]);
        $display("x6  = %0d", check_reg[6]);
        $display("x7  = %0d", check_reg[7]);
        $display("x8  = %0d", check_reg[8]);
        $display("x9  = %0d", check_reg[9]);
        $display("x10 = %0d", check_reg[10]);

        if (check_reg[5] !== 32'd5) begin
            $error("FAIL: x5 should be 5, got %0d", check_reg[5]);
            fail_count = fail_count + 1;
        end

        if (check_reg[6] !== 32'd3) begin
            $error("FAIL: x6 should be 3, got %0d", check_reg[6]);
            fail_count = fail_count + 1;
        end

        if (check_reg[7] !== 32'd8) begin
            $error("FAIL: x7 should be 8, got %0d", check_reg[7]);
            fail_count = fail_count + 1;
        end

        if (check_reg[8] !== 32'd10) begin
            $error("FAIL: x8 should be 10, got %0d", check_reg[8]);
            fail_count = fail_count + 1;
        end

        if (check_reg[9] !== 32'd1) begin
            $error("FAIL: x9 should be 1, got %0d", check_reg[9]);
            fail_count = fail_count + 1;
        end

        if (check_reg[10] !== 32'd11) begin
            $error("FAIL: x10 should be 11, got %0d", check_reg[10]);
            fail_count = fail_count + 1;
        end

        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED with %0d errors", fail_count);
$finish;
    end
    
    always @(negedge clk) begin
    if (rst) begin
        $display("[%0t] WB: RegWriteW=%b RDW=%0d ResultSrcW=%b ALU_ResultW=%h ReadDataW=%h ResultW=%h",
                 $time,
                 dut.RegWriteW,
                 dut.RDW,
                 dut.ResultSrcW,
                 dut.ALU_ResultW,
                 dut.ReadDataW,
                 dut.ResultW);

        if (dut.RegWriteW && dut.RDW != 5'd0) begin
            check_reg[dut.RDW] = dut.ResultW;
            $display("[%0t] WRITEBACK CAPTURED: x%0d <= %0d",
                     $time, dut.RDW, dut.ResultW);
        end
    end

end

endmodule

/*module tb();

    reg clk=0, rst;
    
    always begin
        clk = ~clk;
        #50;
    end

    initial begin
        rst <= 1'b0;
        #200;
        rst <= 1'b1;
        #1500;

    if (dut.Decode.register.regs[5] !== 32'd5)
        $error("FAIL: x5 should be 5");

    if (dut.Decode.register.regs[6] !== 32'd3)
        $error("FAIL: x6 should be 3");

    if (dut.Decode.register.regs[7] !== 32'd8)
        $error("FAIL: x7 should be 8");

    if (dut.Decode.register.regs[8] !== 32'd10)
        $error("FAIL: x8 should be 10");

    if (dut.Decode.register.regs[9] !== 32'd1)
        $error("FAIL: x9 should be 1");

    if (dut.Decode.register.regs[10] !== 32'd11)
        $error("FAIL: x10 should be 11");

    $display("ALL TESTS PASSED");
        $finish;    
    end

    Pipeline_top dut (.clk(clk), .rst(rst));
endmodule
*/

