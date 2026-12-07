// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  pc_reg.v -- ARQUIVO DO ALUNO (Passo 5)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps
module pc_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire [31:0] next_pc,
    output reg  [31:0] pc
);
    // TODO: reset síncrono em 0; atualiza na borda se en = 1.
    //esse é bem curto.
    //esse tinah nem como errar.
    
    always @(posedge clk) begin
        if (rst) begin
            pc <= 32'd0; //aqui ele só vai resetar.
        end else if (en) begin
            pc <= next_pc;
        end
    end

endmodule
`default_nettype wire
