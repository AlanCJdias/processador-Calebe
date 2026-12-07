// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  imem.v -- ARQUIVO DO ALUNO (Passo 6)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps
module imem (
    input  wire [31:0] addr,
    output wire [31:0] instr,
    output wire        fault
);

    
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO (carregada pelo testbench)
    

    // TODO: instr = mem[addr[12:2]]; fault se addr > `TEXT_LAST ou desalinhado.
    
    assign instr = mem[addr[12:2]];
    assign fault = (addr > `TEXT_LAST) || (addr[1:0] != 2'b00); //pe os dois últimso bits tem que ser iguais a 0.

endmodule
`default_nettype wire
