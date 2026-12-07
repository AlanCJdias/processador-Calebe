// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  alu.v -- ARQUIVO DO ALUNO (Passo 1)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`timescale 1ns/1ps
`include "riscv_defs.vh"
module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_op,     // ALU_ADD, ALU_SUB, ... (riscv_defs.vh)
    output reg  [31:0] result
);

//é só copiar o que já tinah feito com os nomes que o professor pediu.
//tá tudo funcionando certo no tb.
//tem que usar aquele negócio de `include "riscv_defs.vh". 

    always @(*) begin
        result = 32'd0;

        case (alu_op)
            `ALU_ADD: result = a + b;
            `ALU_SUB:result = a - b;
            `ALU_AND: result = a & b;
            `ALU_OR: result = a | b;
            `ALU_XOR:result = a ^ b;
            `ALU_SLL: result = a << b[4:0];
            `ALU_SRL: result = a >> b[4:0];
            `ALU_SRA: result = $signed(a) >>> b[4:0];
            `ALU_SLT: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            `ALU_SLTU:result = (a < b) ? 32'd1 : 32'd0;
            default: result = 32'd0;
        endcase
    end

endmodule
`default_nettype wire
