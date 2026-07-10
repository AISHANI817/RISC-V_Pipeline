module alu_de5(
    input [1:0] ALUOp,
    input [2:0] funct3,
    input [6:0] funct7, op,
  output [2:0] ALUControl
);

assign ALUControl = ( ALUOp == 2'b00) ? 3'b000 : 
  (ALUOp == 2'b01) ? 3'b001 : 
  ((ALUOp == 2'b10) & (funct3 == 3'b000) & ({op[5],funct7[5]} == 2'b11)) ? 3'b001 :
  ((ALUOp == 2'b10) & (funct3 == 3'b000) & ({op[5],funct7[5]} != 2'b11)) ? 3'b000 :
  ((ALUOp == 2'b10) & (funct3 == 3'b010)) ? 3'b101 : 
  ((ALUOp == 2'b10) & (funct3 == 3'b110)) ? 3'b011 : 
  ((ALUOp == 2'b10) & (funct3 == 3'b111)) ? 3'b010 : 3'b000 ;
endmodule

/*

module tb;

  reg [1:0] ALUOp;
  reg [2:0] funct3;
  wire [2:0] ALUControl;

  // Instantiate DUT
  alu_de uut (
    .ALUOp(ALUOp),
    .funct3(funct3),
    .ALUControl(ALUControl)
  );

  initial begin
    $display("ALUOp funct3 -> ALUControl");

    // Monitor values
    $monitor("%b     %b    -> %b", ALUOp, funct3, ALUControl);

    // Test cases

    ALUOp = 2'b10; funct3 = 3'b000; #10; // ADD
    ALUOp = 2'b10; funct3 = 3'b010; #10; // SLT
    ALUOp = 2'b10; funct3 = 3'b110; #10; // OR
    ALUOp = 2'b10; funct3 = 3'b111; #10; // AND

    // Non-matching cases
    ALUOp = 2'b00; funct3 = 3'b000; #10;
    ALUOp = 2'b01; funct3 = 3'b111; #10;

    // Random tests
    repeat(5) begin
      ALUOp  = $random % 4;
      funct3 = $random % 8;
      #10;
    end

    $finish;
  end

endmodule
*/
