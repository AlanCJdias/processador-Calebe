// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  lsu.v -- ARQUIVO DO ALUNO (Passo 7)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps
module lsu (
    input  wire [31:0] addr,       // nome OBRIGATÓRIO (lido pelo testbench do topo)
    input  wire [31:0] store_data,
    input  wire [2:0]  funct3,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] dmem_rdata,
    output wire        dmem_we,
    output reg  [3:0]  dmem_be,
    output reg  [31:0] dmem_wdata,
    output reg  [31:0] load_data,
    output wire        fault       // nome OBRIGATÓRIO
);
    wire active_mem   = mem_read || mem_write;
    wire out_of_range = (addr < `DATA_BASE) || (addr > `DATA_END);

    // Desalinhamento depende do tamanho do acesso em funct3[1:0]:
    // 2'b00 = byte (nunca desalinha), 2'b01 = halfword (addr[0]!=0), 2'b10 = word (addr[1:0]!=0)
    reg misaligned;
    always @(*) begin
        case (funct3[1:0])
            2'b00:   misaligned = 1'b0;
            2'b01:   misaligned = (addr[0] != 1'b0);
            2'b10:   misaligned = (addr[1:0] != 2'b00);
            default: misaligned = 1'b1;
        endcase
    end

    assign fault   = active_mem && (out_of_range || misaligned);
    assign dmem_we = mem_write && !fault;

    // 1. Preparação dos Stores (dmem_be e dmem_wdata com byte/halfword replicado)
    always @(*) begin
        dmem_be    = 4'b0000;
        dmem_wdata = 32'd0;

        if (mem_write && !fault) begin
            case (funct3)
                3'b000: begin // SB: replica store_data[7:0] nos 4 bytes
                    dmem_wdata = {4{store_data[7:0]}};
                    case (addr[1:0])
                        2'b00: dmem_be = 4'b0001;
                        2'b01: dmem_be = 4'b0010;
                        2'b10: dmem_be = 4'b0100;
                        2'b11: dmem_be = 4'b1000;
                    endcase
                end
                3'b001: begin // SH: replica store_data[15:0] nas 2 meias-palavras
                    dmem_wdata = {2{store_data[15:0]}};
                    dmem_be    = addr[1] ? 4'b1100 : 4'b0011;
                end
                3'b010: begin // SW: palavra inteira
                    dmem_be    = 4'b1111;
                    dmem_wdata = store_data;
                end
                default: begin
                    dmem_be    = 4'b0000;
                    dmem_wdata = 32'd0;
                end
            endcase
        end
    end

    // 2. Seleção e extensão de sinal/zero para os Loads (load_data)
    reg [7:0]  byte_sel;
    reg [15:0] half_sel;

    always @(*) begin
        case (addr[1:0])
            2'b00: byte_sel = dmem_rdata[7:0];
            2'b01: byte_sel = dmem_rdata[15:8];
            2'b10: byte_sel = dmem_rdata[23:16];
            2'b11: byte_sel = dmem_rdata[31:24];
        endcase

        half_sel = addr[1] ? dmem_rdata[31:16] : dmem_rdata[15:0];

        case (funct3)
            3'b000:  load_data = {{24{byte_sel[7]}}, byte_sel};  // LB  (com sinal)
            3'b001:  load_data = {{16{half_sel[15]}}, half_sel}; // LH  (com sinal)
            3'b010:  load_data = dmem_rdata;                     // LW
            3'b100:  load_data = {24'd0, byte_sel};              // LBU (sem sinal)
            3'b101:  load_data = {16'd0, half_sel};              // LHU (sem sinal)
            default: load_data = 32'd0;
        endcase
    end

endmodule
`default_nettype wire
