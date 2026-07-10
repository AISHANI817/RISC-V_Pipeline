module alu5(a,b,res,alucontrol,c,z,n,v);
  input [31:0] a,b;
  input [2:0] alucontrol;
  output c,v,z,n;
  output [31:0] res;

  wire cout;
  wire[31:0]sum;
   wire [32:0] sum_ext;
    wire [31:0] b_mux;
assign b_mux = (alucontrol[0]) ? ~b : b;

  assign sum_ext = {1'b0, a} + {1'b0, b_mux} + alucontrol[0];

  assign sum  = sum_ext[31:0];
  assign cout = sum_ext[32];
 // assign sum = (alucontrol[0] == 1'b0) ? (a + b) : (a+((~b)+1));
  assign res = (alucontrol == 3'b000) ? sum :
    (alucontrol == 3'b001) ? sum : 
    (alucontrol == 3'b010) ? a&b : 
    (alucontrol == 3'b011) ? a|b : 
    (alucontrol == 3'b101) ? {{31{1'b0}},(sum[31])} : {32{1'b0}};

 // assign v = ((sum[31] ^ a[31]) & (~(alucontrol[0] ^ b[31] ^ a[31])) &  (~alucontrol[1]));
     assign v = (~alucontrol[1]) & (a[31] ^ sum[31]) & ~(a[31] ^ b_mux[31]);
 assign c = ((~alucontrol[1]) & cout);
    assign z = (res == 32'b0);
    assign n = res[31];

endmodule
