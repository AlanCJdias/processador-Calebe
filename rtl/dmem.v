// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  dmem.v -- ARQUIVO DO ALUNO (Passo 7)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps
module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [3:0]  be,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO; mem[i] = endereço 0x2000 + 4i

    //`define DATA_BASE salvando aqui no arquivo. Devo usar ele.

    // TODO: leitura combinacional de mem[addr[12:2]]; escrita na borda apenas
    //       dos bytes com be[k] = 1.

    //oh loko, essa jogada do b[k] foi genial.

    always @(posedge clk) begin
        if (we) begin //se a escrita estiver ativa.
            if (be[0]) mem[addr[12:2]][7:0]   <= wdata[7:0];
            if (be[1]) mem[addr[12:2]][15:8]  <= wdata[15:8];
            if (be[2]) mem[addr[12:2]][23:16] <= wdata[23:16];
            if (be[3]) mem[addr[12:2]][31:24] <= wdata[31:24];
        end
    end

    assign rdata = mem[addr[12:2]];

endmodule
`default_nettype wire
