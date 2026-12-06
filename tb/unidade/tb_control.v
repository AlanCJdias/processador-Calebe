// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  tb_control.v -- Testbench Unitario Autoverificavel (Passo 4)
//  Nome: Alan Cristian de Jesus Dias   Matricula: 202500032763
//
//  Orientado a tabela (Secao 7): vetores RV32I + RV32M + MULA mais 15
//  codificacoes ilegais. Cada vetor traz a palavra de controle COMPLETA
//  esperada e ela e comparada de uma vez, com !== (pega X e Z).
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_control;

    reg  [31:0] instr;
    wire        reg_write;
    wire [1:0]  asel;
    wire        bsel;
    wire [3:0]  alu_op;
    wire [2:0]  imm_sel;
    wire        mem_read;
    wire        mem_write;
    wire [1:0]  wb_sel;
    wire        branch;
    wire        jal;
    wire        jalr;
    wire        is_ecall;
    wire        is_ebreak;
    wire        illegal;
    wire        seletorMult;

    integer erros = 0, testes = 0;

    control dut (
        .instr(instr),         .reg_write(reg_write), .asel(asel),         .bsel(bsel),
        .alu_op(alu_op),       .imm_sel(imm_sel),     .mem_read(mem_read), .mem_write(mem_write),
        .wb_sel(wb_sel),       .branch(branch),       .jal(jal),           .jalr(jalr),
        .is_ecall(is_ecall),   .is_ebreak(is_ebreak), .illegal(illegal),   .seletorMult(seletorMult)
    );

    // Palavra de controle completa (22 bits). Ordem dos campos:
    // {reg_write, asel, bsel, alu_op, imm_sel, mem_read, mem_write, wb_sel,
    //  branch, jal, jalr, is_ecall, is_ebreak, illegal, seletorMult}
    wire [21:0] ctrl = {reg_write, asel, bsel, alu_op, imm_sel, mem_read, mem_write,
                        wb_sel, branch, jal, jalr, is_ecall, is_ebreak, illegal, seletorMult};

    task verifica(input [31:0] palavra, input [21:0] esperado, input [8*16-1:0] nome);
        begin
            instr = palavra;
            #1 testes = testes + 1;
            if (ctrl !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s (instr=%h):", nome, palavra);
                $display("     obtido   = %b", ctrl);
                $display("     esperado = %b", esperado);
            end
        end
    endtask

    initial begin
        // ---- R: add sub sll slt sltu xor srl sra or and
        verifica({7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ADD");
        verifica({7'b0100000, 5'd2, 5'd1, 3'b000, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SUB, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SUB");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b001, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SLL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLL");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b010, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SLT, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLT");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b011, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SLTU, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLTU");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b100, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_XOR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "XOR");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b101, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SRL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRL");
        verifica({7'b0100000, 5'd2, 5'd1, 3'b101, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SRA, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRA");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b110, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_OR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "OR");
        verifica({7'b0000000, 5'd2, 5'd1, 3'b111, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_AND, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "AND");

        // ---- RV32M (funct7 = 7'b0000001): mul mulh mulhsu mulhu div divu rem remu
        verifica({7'b0000001, 5'd2, 5'd1, 3'b000, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "MUL");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b001, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "MULH");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b010, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "MULHSU");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b011, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "MULHU");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b100, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "DIV");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b101, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "DIVU");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b110, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "REM");
        verifica({7'b0000001, 5'd2, 5'd1, 3'b111, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "REMU");

        // ---- Extensao propria: MULA (opcode 7'b0001011, formato I)
        verifica({12'd5, 5'd1, 3'b000, 5'd3, 7'b0001011},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "MULA");

        // ---- I (aritmeticas): addi slti sltiu xori ori andi / slli srli srai
        verifica({12'hFFF, 5'd1, 3'b000, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ADDI");
        verifica({12'h5, 5'd1, 3'b010, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SLT, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLTI");
        verifica({12'hFFF, 5'd1, 3'b011, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SLTU, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLTIU");
        verifica({12'hF0, 5'd1, 3'b100, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_XOR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "XORI");
        verifica({12'h7FF, 5'd1, 3'b110, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_OR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ORI");
        verifica({12'h800, 5'd1, 3'b111, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_AND, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ANDI");
        verifica({7'b0000000, 5'd4, 5'd1, 3'b001, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SLL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLLI");
        verifica({7'b0000000, 5'd4, 5'd1, 3'b101, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SRL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRLI");
        verifica({7'b0100000, 5'd4, 5'd1, 3'b101, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SRA, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRAI");

        // ---- Loads: lb lh lw lbu lhu
        verifica({12'd8, 5'd1, 3'b000, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LB");
        verifica({12'd8, 5'd1, 3'b001, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LH");
        verifica({12'd8, 5'd1, 3'b010, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LW");
        verifica({12'd8, 5'd1, 3'b100, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LBU");
        verifica({12'd8, 5'd1, 3'b101, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LHU");

        // ---- Stores: sb sh sw
        verifica({7'd0, 5'd2, 5'd1, 3'b000, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_S, 1'b0, 1'b1, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SB");
        verifica({7'd0, 5'd2, 5'd1, 3'b001, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_S, 1'b0, 1'b1, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SH");
        verifica({7'd0, 5'd2, 5'd1, 3'b010, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_S, 1'b0, 1'b1, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SW");

        // ---- Desvios: beq bne blt bge bltu bgeu
        verifica({7'd0, 5'd2, 5'd1, 3'b000, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BEQ");
        verifica({7'd0, 5'd2, 5'd1, 3'b001, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BNE");
        verifica({7'd0, 5'd2, 5'd1, 3'b100, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BLT");
        verifica({7'd0, 5'd2, 5'd1, 3'b101, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BGE");
        verifica({7'd0, 5'd2, 5'd1, 3'b110, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BLTU");
        verifica({7'd0, 5'd2, 5'd1, 3'b111, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BGEU");

        // ---- lui, auipc, jal, jalr
        verifica({20'h12345, 5'd3, `OP_LUI},
                 {1'b1, `ASEL_ZERO, `BSEL_IMM, `ALU_ADD, `IMM_U, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LUI");
        verifica({20'h12345, 5'd3, `OP_AUIPC},
                 {1'b1, `ASEL_PC, `BSEL_IMM, `ALU_ADD, `IMM_U, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "AUIPC");
        verifica({20'h10, 5'd1, `OP_JAL},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_J, 1'b0, 1'b0, `WB_PC4, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "JAL");
        verifica({12'd4, 5'd1, 3'b000, 5'd2, `OP_JALR},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_PC4, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0}, "JALR");

        // ---- fence, ecall, ebreak
        verifica({4'b0000, 4'b1111, 4'b1111, 5'd0, 3'b000, 5'd0, `OP_FENCE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "FENCE");
        verifica(`INSTR_ECALL,
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0}, "ECALL");
        verifica(`INSTR_EBREAK,
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0}, "EBREAK");

        // ---- Codificacoes ilegais: tudo no valor padrao e illegal = 1
        verifica({25'd0, 7'h7F},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_OPCODE");
        verifica({25'd0, 7'b0000000},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_ZERO");
        verifica({7'b0100000, 5'd2, 5'd1, 3'b111, 5'd3, `OP_R},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_R_F7");
        verifica({7'b0100000, 5'd4, 5'd1, 3'b001, 5'd3, `OP_IMM},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_SLLI");
        verifica({7'b0000001, 5'd4, 5'd1, 3'b101, 5'd3, `OP_IMM},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_SRLI");
        verifica({12'd0, 5'd1, 3'b011, 5'd3, `OP_LOAD},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_LOAD_011");
        verifica({12'd0, 5'd1, 3'b110, 5'd3, `OP_LOAD},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_LOAD_110");
        verifica({7'd0, 5'd2, 5'd1, 3'b011, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_STORE_011");
        verifica({7'd0, 5'd2, 5'd1, 3'b100, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_STORE_100");
        verifica({7'd0, 5'd2, 5'd1, 3'b010, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_BR_010");
        verifica({7'd0, 5'd2, 5'd1, 3'b011, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_BR_011");
        verifica({12'd0, 5'd1, 3'b001, 5'd2, `OP_JALR},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_JALR_F3");
        verifica(32'h30002573,
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_CSR");
        verifica({12'd0, 5'd0, 3'b000, 5'd1, `OP_SYSTEM},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_ECALL_RD");
        verifica({12'd0, 5'd0, 3'b001, 5'd0, `OP_FENCE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "INV_FENCE_I");

        if (erros == 0) $display("TESTE OK: tb_control (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_control (%0d de %0d)", erros, testes);
        $finish;
    end

endmodule
`default_nettype wire