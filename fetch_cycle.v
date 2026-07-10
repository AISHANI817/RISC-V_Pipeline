`include "mux5.v"
`include "pc_reg5.v"
`include "instr_mem5.v"
`include "pc_adder5.v"

module fetch_cycle(clk, rst, pcsrc_e, pctarget_e, instrd, pcd, pcplus4d);
  input clk,rst;
  input pcsrc_e;
  input[31:0] pctarget_e;
  output [31:0] instrd, pcd, pcplus4d;

  wire  [31:0] pc_f, pcf, instrf, pcplus4f;

  reg [31:0] instrf_reg;
  reg [31:0] pcf_reg, pcplus4f_reg;

  //mux
mux5 mux5(.a(pcplus4f),.b(pctarget_e),.s(pcsrc_e),.c(pc_f));

// program counter
pc_reg5 program_counter(.pc_next(pc_f), .clk(clk), .rst(rst), .PC(pcf));

//instr mem
instr_mem5 imem(.a(pcf),.rd(instrf), .rst(rst));

//pc_adder

pc4_5 pc4_5(.a(pcf),.b(32'd4),.c(pcplus4f));
// Fetch cycle logic says
// whenever rst is applied all the registers should be initialized as zero if
// if clk is applied all the registers must contains the current/updated value
always @(posedge clk or negedge rst) begin
        if(rst == 1'b0) begin
            instrf_reg <= 32'h00000000;
            pcf_reg <= 32'h00000000;
            pcplus4f_reg <= 32'h00000000;
          end 
          else begin
            instrf_reg <= instrf;
            pcf_reg <= pcf;
            pcplus4f_reg <= pcplus4f;
        end
    end

    // assigning the register value to the o/p port
    // wheneve the rst is applied to the design my o/p will be zero
assign  instrd = (rst == 1'b0) ? 32'h00000000 : instrf_reg;
    assign  pcd = (rst == 1'b0) ? 32'h00000000 : pcf_reg;
    assign  pcplus4d = (rst == 1'b0) ? 32'h00000000 : pcplus4f_reg;
 always @(posedge clk) begin
        $display("------------------------------------------------");
        $display("[%0t] rst=%b pcsrc_e=%b pctarget_e=%h", 
                  $time, rst, pcsrc_e, pctarget_e);
        $display("[%0t] pcf      = %h", $time, pcf);
        $display("[%0t] pcplus4f = %h", $time, pcplus4f);
        $display("[%0t] pc_f     = %h", $time, pc_f);
        $display("[%0t] instrf   = %h", $time, instrf);
        $display("[%0t] pcd      = %h", $time, pcd);
        $display("[%0t] pcplus4d = %h", $time, pcplus4d);
        $display("[%0t] instrd   = %h", $time, instrd);
    end

endmodule

module tb();
    reg clk, rst, pcsrc_e;
  reg [31:0] pctarget_e;
  wire [31:0] instrd, pcd, pcplus4d;

  // instanciating the signals
  fetch_cycle fetch_cycle(.clk(clk),.rst(rst), .pcsrc_e(pcsrc_e), .pctarget_e(pctarget_e), .instrd(instrd),.pcd(pcd), .pcplus4d(pcplus4d));

//  genertation of clk 
  always #5 begin
    clk=~clk;
  end
  initial begin
    clk = 0;
    rst = 0;
     pcsrc_e = 0;
    pctarget_e = 32'h00000000;
    #20;
    rst <= 1;
   // pcsrc_e <= 1'b0;
    //pctarget_e<= 32'h00000000;
    #100;
    $finish;
  end
endmodule





