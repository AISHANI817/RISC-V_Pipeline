`include "mux5.v"

module writeback_cycle(clk, rst, ResultSrcW, PCPlus4W, ALU_ResultW, ReadDataW, ResultW);

// Declaration of IOs
input clk, rst, ResultSrcW;
input [31:0] PCPlus4W, ALU_ResultW, ReadDataW;

output [31:0] ResultW;

// Declaration of Module
mux5 result_mux (    
                .a(ALU_ResultW),
                .b(ReadDataW),
                .s(ResultSrcW),
                .c(ResultW)
                );
endmodule



module tb;

    reg clk, rst;
    reg ResultSrcW;
    reg [31:0] PCPlus4W, ALU_ResultW, ReadDataW;

    wire [31:0] ResultW;

    writeback_cycle dut (
        .clk(clk),
        .rst(rst),
        .ResultSrcW(ResultSrcW),
        .PCPlus4W(PCPlus4W),
        .ALU_ResultW(ALU_ResultW),
        .ReadDataW(ReadDataW),
        .ResultW(ResultW)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 0;

        ALU_ResultW = 32'd100;
        ReadDataW   = 32'd555;
        PCPlus4W    = 32'd4;

        // Select ALU result
        ResultSrcW = 0;
        #1;

        $display("--------------------------------");
        $display("ALU WRITEBACK TEST");
        $display("ResultSrcW  = %b", ResultSrcW);
        $display("ALU_ResultW = %0d", ALU_ResultW);
        $display("ResultW     = %0d", ResultW);

        if (ResultW == 32'd100)
            $display("PASS: ResultW selected ALU_ResultW");
        else
            $display("FAIL");

        // Select memory read data
        ResultSrcW = 1;
        #1;

        $display("--------------------------------");
        $display("LOAD WRITEBACK TEST");
        $display("ResultSrcW = %b", ResultSrcW);
        $display("ReadDataW  = %0d", ReadDataW);
        $display("ResultW    = %0d", ResultW);

        if (ResultW == 32'd555)
            $display("PASS: ResultW selected ReadDataW");
        else
            $display("FAIL");

        // Change ALU result immediately
        ALU_ResultW = 32'd999;
        ResultSrcW = 0;
        #1;

        $display("--------------------------------");
        $display("PIPELINE CHECK");
        $display("Changed ALU_ResultW immediately");
        $display("ResultW = %0d", ResultW);

        if (ResultW == 32'd999)
            $display("NOT PIPELINED: Writeback is combinational mux");
        else
            $display("PIPELINED");

        $display("--------------------------------");

        #20;
        $finish;
    end

endmodule
