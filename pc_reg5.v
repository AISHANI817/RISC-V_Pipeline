module pc_reg5(pc_next, clk, rst, PC);
    
      input [31:0] pc_next;
  input clk,rst;
  output reg [31:0] PC;

  always@(posedge clk)begin
    if (rst == 1'b0)
PC<= {32{1'b0}};
else
  PC <= pc_next;
end
endmodule

