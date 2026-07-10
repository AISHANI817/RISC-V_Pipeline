module sign_ext5(in,imm_ext,immsrc);
  input [31:0] in;
    input [1:0] immsrc;
  output [31:0] imm_ext;

  assign imm_ext =(immsrc == 2'b00) ? {{20{in[31]}}, in[31:20]} : (immsrc ==2'b01) ? {{20{in[31]}}, in[31:25], in[11:7]} : 32'h00000000; 

endmodule
