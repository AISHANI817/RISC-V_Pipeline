module main_de(
    input  [6:0] Op,
    output RegWrite,
    output ALUSrc,
    output MemWrite,
    output ResultSrc,
    output Branch,
    output [1:0] ImmSrc,
    output [1:0] ALUOp
);

    // RegWrite = 1 for lw, R-type, and I-type arithmetic like addi
    assign RegWrite = (Op == 7'b0000011 ||   // lw
                       Op == 7'b0110011 ||   // R-type
                       Op == 7'b0010011)     // I-type arithmetic: addi
                      ? 1'b1 : 1'b0;

    // Immediate source
    assign ImmSrc = (Op == 7'b0100011) ? 2'b01 :   // S-type
                    (Op == 7'b1100011) ? 2'b10 :   // B-type
                                         2'b00;     // I-type / lw / addi

    // ALUSrc = 1 when second ALU input should be immediate
    assign ALUSrc = (Op == 7'b0000011 ||   // lw
                     Op == 7'b0100011 ||   // sw
                     Op == 7'b0010011)     // addi
                    ? 1'b1 : 1'b0;

    // MemWrite = 1 only for store
    assign MemWrite = (Op == 7'b0100011) ? 1'b1 : 1'b0;

    // ResultSrc = 1 only for load, because WB data comes from memory
    assign ResultSrc = (Op == 7'b0000011) ? 1'b1 : 1'b0;

    // Branch = 1 only for branch instruction
    assign Branch = (Op == 7'b1100011) ? 1'b1 : 1'b0;

    // ALUOp
    assign ALUOp = (Op == 7'b0110011) ? 2'b10 :    // R-type
                   (Op == 7'b0010011) ? 2'b10 :    // I-type arithmetic: addi
                   (Op == 7'b1100011) ? 2'b01 :    // branch
                                        2'b00;      // lw/sw = add

endmodule


/*module main_de(
    input [6:0]Op,
    output RegWrite,ALUSrc,MemWrite,ResultSrc,Branch,
    output [1:0]ImmSrc,ALUOp);
 

    // lw - I-type | R-type 
    assign RegWrite = (Op == 7'b0000011 | Op == 7'b0110011) ? 1'b1 : 1'b0 ;
// S-type | B-type
    assign ImmSrc = (Op == 7'b0100011) ? 2'b01 : (Op == 7'b1100011) ? 2'b10 : 2'b00 ;
// Load I-type | B-Type
    assign ALUSrc = (Op == 7'b0000011 | Op == 7'b0100011) ? 1'b1 : 1'b0 ;
// S-Type
    assign MemWrite = (Op == 7'b0100011) ? 1'b1 : 1'b0 ;
// Load I type     
    assign ResultSrc = (Op == 7'b0000011) ? 1'b1 : 1'b0 ;
// B-type
    assign Branch = (Op == 7'b1100011) ? 1'b1 : 1'b0 ;
// R-type | B-type
    assign ALUOp = (Op == 7'b0110011) ? 2'b10 : (Op == 7'b1100011) ? 2'b01 : 2'b00 ;
 
endmodule
*/
