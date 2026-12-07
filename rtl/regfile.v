// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  regfile.v -- ARQUIVO DO ALUNO (Passo 2)
//  Nome: Alan Cristian de Jesus Dias   Matrícula:202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================

`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps
module regfile (
    input  wire        clk,
    input  wire        rst,        // síncrono, ativo em 1
    input  wire        we,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] x [0:31];           // nome OBRIGATÓRIO (lido pelo testbench do topo)
    integer i; 
    
    //aqui é o banco de registradores.
    //No reset síncrono, zere todos e carregue x2 = 0x3FFC e x3 = 0x1800
    //quando reseta, num é um reset de verdaded.

    always @(posedge clk) begin //esse daqui é aepans para fazer o reset.
        if(rst) begin
            //reset está feito.
            for (i = 0; i < 32; i = i + 1 ) begin
                x[i] <= 32'd0; //aqui ele zera.
            end
            x[2] <= `SP_INIT;
            x[3] <= `GP_INIT;
        end else if(we && rd != 5'b0) begin
            x[rd] <= wd; //vai receber o valor normal
        end
    end


    // TODO: leituras combinacionais; escrita na borda de subida se we e rd != 0;
    //       reset: todos 0, exceto x2 = `SP_INIT e x3 = `GP_INIT.

    assign rd1 = (rs1 == 5'b0) ? 32'd0 : x[rs1];
    assign rd2 = (rs2 == 5'b0) ? 32'd0 : x[rs2];

endmodule
`default_nettype wire
