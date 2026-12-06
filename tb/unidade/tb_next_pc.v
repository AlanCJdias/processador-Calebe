`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_next_pc;

    reg  [31:0] pc;
    reg  [31:0] imm;
    reg  [31:0] alu_result;
    reg         branch;
    reg         take;
    reg         jal;
    reg         jalr;

    wire [31:0] pc_plus4;
    wire [31:0] next_pc;

    integer erros;

    next_pc dut (
        .pc(pc),
        .imm(imm),
        .alu_result(alu_result),
        .branch(branch),
        .take(take),
        .jal(jal),
        .jalr(jalr),
        .pc_plus4(pc_plus4),
        .next_pc(next_pc)
    );

    task verificar_next_pc;
        input [31:0]     pc_plus4_esp;
        input [31:0]     next_pc_esp;
        input [8*32-1:0] rotulo;
        begin
            #1;
            if (pc_plus4 !== pc_plus4_esp) begin
                $display("FALHOU [%0s]: pc_plus4 = 0x%08h (esperado: 0x%08h)",
                         rotulo, pc_plus4, pc_plus4_esp);
                erros = erros + 1;
            end
            if (next_pc !== next_pc_esp) begin
                $display("FALHOU [%0s]: next_pc = 0x%08h (esperado: 0x%08h)",
                         rotulo, next_pc, next_pc_esp);
                erros = erros + 1;
            end
        end
    endtask

    initial begin
        erros      = 0;
        pc         = 32'h0000_0000;
        imm        = 32'd0;
        alu_result = 32'd0;
        branch     = 1'b0;
        take       = 1'b0;
        jal        = 1'b0;
        jalr       = 1'b0;

        // 1. Sequencial padrao: pc + 4
        pc = 32'h0000_0100;
        imm = 32'd64;
        branch = 1'b0; take = 1'b0; jal = 1'b0; jalr = 1'b0;
        verificar_next_pc(32'h0000_0104, 32'h0000_0104, "seq_pc4");

        // 2. Branch com take=0 nao deve desviar mesmo com branch=1
        pc = 32'h0000_0200;
        imm = 32'd32;
        branch = 1'b1; take = 1'b0; jal = 1'b0; jalr = 1'b0;
        verificar_next_pc(32'h0000_0204, 32'h0000_0204, "br_nao_tomado");

        // 3. take=1 com branch=0 nao deve desviar
        pc = 32'h0000_0200;
        imm = 32'd32;
        branch = 1'b0; take = 1'b1; jal = 1'b0; jalr = 1'b0;
        verificar_next_pc(32'h0000_0204, 32'h0000_0204, "take_sem_br");

        // 4. Branch tomado para frente (pc + imm)
        pc = 32'h0000_0200;
        imm = 32'd24;
        branch = 1'b1; take = 1'b1; jal = 1'b0; jalr = 1'b0;
        verificar_next_pc(32'h0000_0204, 32'h0000_0218, "br_tom_frente");

        // 5. Branch tomado para tras (imm negativo)
        pc = 32'h0000_0200;
        imm = -32'd16;
        branch = 1'b1; take = 1'b1; jal = 1'b0; jalr = 1'b0;
        verificar_next_pc(32'h0000_0204, 32'h0000_01F0, "br_tom_tras");

        // 6. JAL (pc + imm, mesmo com branch=0 e take=0)
        pc = 32'h0000_0300;
        imm = 32'd40;
        branch = 1'b0; take = 1'b0; jal = 1'b1; jalr = 1'b0;
        verificar_next_pc(32'h0000_0304, 32'h0000_0328, "jal_salto");

        // 7. JALR com alu_result impar -> zera bit 0 (& ~32'd1)
        pc = 32'h0000_0300;
        imm = 32'd12;
        alu_result = 32'h0000_0403;
        branch = 1'b1; take = 1'b1; jal = 1'b1; jalr = 1'b1;
        verificar_next_pc(32'h0000_0304, 32'h0000_0402, "jalr_par_lsb0");

        if (erros == 0)
            $display("TESTE OK");
        else
            $display("FALHOU com %0d erro(s).", erros);

        $finish;
    end

endmodule
`default_nettype wire