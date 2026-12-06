`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_immgen;
    reg  [31:0] instr;
    reg  [2:0]  imm_sel;
    wire [31:0] imm;
    integer erros = 0, testes = 0;

    immgen dut (
        .instr(instr),
        .imm_sel(imm_sel),
        .imm(imm)
    );

    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (imm !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: instr=%h sel=%0d -> %h (esperado %h)",
                         nome, instr, imm_sel, imm, esperado);
            end
        end
    endtask

    initial begin
        // ====================================================================
        // 1) Formato I (imm[11:0] = instr[31:20])
        // ====================================================================
        imm_sel = `IMM_I;
        // addi x1, x0, 0
        instr = 32'h00000093; verifica(32'd0,          "I: zero");
        // addi x1, x0, 42
        instr = 32'h02A00093; verifica(32'd42,         "I: positivo (+42)");
        // addi x1, x0, -1
        instr = 32'hFFF00093; verifica(32'hFFFFFFFF,  "I: negativo (-1)");
        // addi x1, x0, 2047 (maximo positivo 12 bits: +2047)
        instr = 32'h7FF00093; verifica(32'd2047,       "I: max (+2047)");
        // addi x1, x0, -2048 (minimo negativo 12 bits: -2048)
        instr = 32'h80000093; verifica(-32'sd2048,     "I: min (-2048)");

        // ====================================================================
        // 2) Formato S (imm[11:5] = instr[31:25], imm[4:0] = instr[11:7])
        // ====================================================================
        imm_sel = `IMM_S;
        // sw x1, 0(x2)
        instr = 32'h00112023; verifica(32'd0,          "S: zero");
        // sw x1, 16(x2)
        instr = 32'h00112823; verifica(32'd16,         "S: positivo (+16)");
        // sw x1, -4(x2)
        instr = 32'hFE112E23; verifica(-32'sd4,        "S: negativo (-4)");
        // sw x1, 2047(x2) (maximo positivo: +2047)
        instr = 32'h7E112FA3; verifica(32'd2047,       "S: max (+2047)");
        // sw x1, -2048(x2) (minimo negativo: -2048)
        instr = 32'h80112023; verifica(-32'sd2048,     "S: min (-2048)");

        // ====================================================================
        // 3) Formato B (imm[12|10:5|4:1|11], imm[0] = 0)
        // ====================================================================
        imm_sel = `IMM_B;
        // beq x0, x0, 0
        instr = 32'h00000063; verifica(32'd0,          "B: zero");
        // beq x0, x0, 8
        instr = 32'h00000463; verifica(32'd8,          "B: positivo (+8)");
        // beq x0, x0, -4 (exemplo resolvido da especificacao: 0xFE000EE3)
        instr = 32'hFE000EE3; verifica(-32'sd4,        "B: negativo (-4)");
        // beq x0, x0, 4094 (maximo positivo 13 bits pares: +4094)
        instr = 32'h7E000FE3; verifica(32'd4094,       "B: max (+4094)");
        // beq x0, x0, -4096 (minimo negativo 13 bits pares: -4096)
        instr = 32'h80000063; verifica(-32'sd4096,     "B: min (-4096)");

        // ====================================================================
        // 4) Formato U (imm[31:12] = instr[31:12], imm[11:0] = 0)
        // ====================================================================
        imm_sel = `IMM_U;
        // lui x1, 0x00000
        instr = 32'h000000B7; verifica(32'h00000000,  "U: zero");
        // lui x1, 0x12345
        instr = 32'h123450B7; verifica(32'h12345000,  "U: positivo (0x12345000)");
        // lui x1, 0x7FFFF (maximo positivo)
        instr = 32'h7FFFF0B7; verifica(32'h7FFFF000,  "U: max pos (0x7FFFF000)");
        // lui x1, 0x80000 (minimo negativo)
        instr = 32'h800000B7; verifica(32'h80000000,  "U: min neg (0x80000000)");
        // auipc x1, 0xFFFFF (-4096)
        instr = 32'hFFFFF097; verifica(32'hFFFFF000,  "U: negativo (-4096)");

        // ====================================================================
        // 5) Formato J (imm[20|10:1|11|19:12], imm[0] = 0)
        // ====================================================================
        imm_sel = `IMM_J;
        // jal x1, 0
        instr = 32'h000000EF; verifica(32'd0,          "J: zero");
        // jal x1, 16
        instr = 32'h010000EF; verifica(32'd16,         "J: positivo (+16)");
        // jal x1, -4
        instr = 32'hFFDFF0EF; verifica(-32'sd4,        "J: negativo (-4)");
        // jal x1, 1048574 (maximo positivo: +1 MiB - 2)
        instr = 32'h7FFFF0EF; verifica(32'sd1048574,   "J: max (+1048574)");
        // jal x1, -1048576 (minimo negativo: -1 MiB)
        instr = 32'h800000EF; verifica(-32'sd1048576,  "J: min (-1048576)");

        if (erros == 0) $display("TESTE OK: tb_immgen (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_immgen (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
`default_nettype wire