/*module data_mem5(clk,rst,we,wd,a,rd);
  
    input clk, rst, we;
    input [31:0] wd,a;
    output [31:0] rd;

  reg [31:0] data_mem[1023:0];

  assign rd = (~rst) ? 32'd0 : data_mem[a];

  always@(posedge clk) begin
    if(we)begin
      data_mem[a] <= wd;
  end
end
initial begin
  data_mem[0] = 32'h00000000;
end
endmodule
*/

module data_mem5(clk, rst, we, wd, a, rd);
  
    input clk, rst, we;
    input [31:0] wd, a;
    output [31:0] rd;

    reg [31:0] data_mem [0:1023];
    integer i;

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            data_mem[i] = 32'd0;

        data_mem[0] = 32'd10;
    end

    assign rd = (~rst) ? 32'd0 : data_mem[a[31:2]];

    always @(posedge clk) begin
        if (rst && we) begin
            data_mem[a[31:2]] <= wd;
        end
    end

endmodule
