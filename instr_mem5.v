/*module instr_mem5(a,rst,rd);
    input [31:0] a;
      input rst;
  output [31:0] rd;

  reg [31:0] mem [255:0];
  assign rd = (rst == 1'b0) ? {32{1'b0}} :  mem[a[31:2]];
  initial begin
   // $readmemh("memfile.hex",mem);
   //initial begin
  mem[0] = 32'hFFC4A303;
  mem[1] = 32'h00832383;
   mem[2] = 32'h0064A423;
    mem[3] = 32'h00B62423;
    mem[4] = 32'h0062E233;
     mem[5] = 32'h00B62423;

  //end
  end
endmodule
*/
module instr_mem5(
    input  [31:0] a,
    input         rst,
    output [31:0] rd
);

  reg [31:0] mem [0:255];
  integer i;

  assign rd = (rst == 1'b0) ? 32'h00000000 : mem[a[31:2]];

/*  initial begin
    // initialize all memory to NOP
    for (i = 0; i < 256; i = i + 1)
      mem[i] = 32'h00000013;   // RISC-V NOP

    mem[0] = 32'hFFC4A303;
    mem[1] = 32'h00832383;
    mem[2] = 32'h0064A423;
    mem[3] = 32'h00B62423;
    mem[4] = 32'h0062E233;
    mem[5] = 32'h00B62423;
  end
*/
 initial begin
  $readmemh("memfile.hex",mem);
end

endmodule
