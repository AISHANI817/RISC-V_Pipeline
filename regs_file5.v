module register(clk,rst, we, a1,a2,a3,wd3,rd1,rd2);
  
    input clk,rst,we;
    input [4:0] a1, a2, a3;
    input [31:0] wd3;
    output [31:0] rd1, rd2;
   reg [31:0] regs [31:0];

   always @(posedge clk)
   begin
     if(we & (a3 != 5'h00))
       regs[a3] <= wd3;
   end

   assign rd1 = (rst == 0) ? 32'b0 : regs[a1];
   assign rd2 = (rst == 0) ? 32'b0 : regs[a2];

   initial begin
     regs[0] = 32'h00000000;
   end
  /* always @(posedge clk) begin
     if (we)
     begin
       regs[a3] <= wd3;
     end
   end */

 endmodule
