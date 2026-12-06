// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  tb_control.v -- Testbench Unitario Autoverificavel (Passo 4)
//  Nome: Alan Cristian de Jesus Dias   Matricula: 202500032763
//
//  Orientado a tabela (Secao 7): um vetor por instrucao (as 40) mais 16 codificacoes
//  ilegais. Cada vetor traz a palavra de controle COMPLETA esperada e ela e comparada
//  de uma vez, com !== (pega X e Z). Onde a tabela tem "-", o esperado e 0.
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
 
    integer erros = 0, testes = 0;
 
    control dut (
        .instr(instr),         .reg_write(reg_write), .asel(asel),         .bsel(bsel),
        .alu_op(alu_op),       .imm_sel(imm_sel),     .mem_read(mem_read), .mem_write(mem_write),
        .wb_sel(wb_sel),       .branch(branch),       .jal(jal),           .jalr(jalr),
        .is_ecall(is_ecall),   .is_ebreak(is_ebreak), .illegal(illegal)
    );
 
    // Palavra de controle completa (21 bits). Ordem dos campos:
    // {reg_write, asel, bsel, alu_op, imm_sel, mem_read, mem_write, wb_sel,
    //  branch, jal, jalr, is_ecall, is_ebreak, illegal}
    wire [20:0] ctrl = {reg_write, asel, bsel, alu_op, imm_sel, mem_read, mem_write,
                        wb_sel, branch, jal, jalr, is_ecall, is_ebreak, illegal};
 
    task verifica(input [31:0] palavra, input [20:0] esperado, input [8*16-1:0] nome);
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
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ADD");   // add x3, x1, x2
        verifica({7'b0100000, 5'd2, 5'd1, 3'b000, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SUB, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SUB");   // sub x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b001, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SLL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLL");   // sll x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b010, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SLT, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLT");   // slt x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b011, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SLTU, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLTU");   // sltu x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b100, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_XOR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "XOR");   // xor x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b101, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SRL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRL");   // srl x3, x1, x2
        verifica({7'b0100000, 5'd2, 5'd1, 3'b101, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_SRA, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRA");   // sra x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b110, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_OR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "OR");   // or x3, x1, x2
        verifica({7'b0000000, 5'd2, 5'd1, 3'b111, 5'd3, `OP_R},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_AND, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "AND");   // and x3, x1, x2
        // ---- I (aritmeticas): addi slti sltiu xori ori andi / slli srli srai
        verifica({12'hFFF, 5'd1, 3'b000, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ADDI");   // addi x3, x1, imm=0xFFF
        verifica({12'h5, 5'd1, 3'b010, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SLT, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLTI");   // slti x3, x1, imm=0x005
        verifica({12'hFFF, 5'd1, 3'b011, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SLTU, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLTIU");   // sltiu x3, x1, imm=0xFFF
        verifica({12'hF0, 5'd1, 3'b100, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_XOR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "XORI");   // xori x3, x1, imm=0x0F0
        verifica({12'h7FF, 5'd1, 3'b110, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_OR, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ORI");   // ori x3, x1, imm=0x7FF
        verifica({12'h800, 5'd1, 3'b111, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_AND, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "ANDI");   // andi x3, x1, imm=0x800
        verifica({7'b0000000, 5'd4, 5'd1, 3'b001, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SLL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SLLI");   // slli x3, x1, 4
        verifica({7'b0000000, 5'd4, 5'd1, 3'b101, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SRL, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRLI");   // srli x3, x1, 4
        verifica({7'b0100000, 5'd4, 5'd1, 3'b101, 5'd3, `OP_IMM},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_SRA, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SRAI");   // srai x3, x1, 4
        // ---- Loads: lb lh lw lbu lhu
        verifica({12'd8, 5'd1, 3'b000, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LB");   // lb x3, 8(x1)
        verifica({12'd8, 5'd1, 3'b001, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LH");   // lh x3, 8(x1)
        verifica({12'd8, 5'd1, 3'b010, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LW");   // lw x3, 8(x1)
        verifica({12'd8, 5'd1, 3'b100, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LBU");   // lbu x3, 8(x1)
        verifica({12'd8, 5'd1, 3'b101, 5'd3, `OP_LOAD},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b1, 1'b0, `WB_MEM, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LHU");   // lhu x3, 8(x1)
        // ---- Stores: sb sh sw
        verifica({7'd0, 5'd2, 5'd1, 3'b000, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_S, 1'b0, 1'b1, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SB");   // sb x2, 0(x1)
        verifica({7'd0, 5'd2, 5'd1, 3'b001, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_S, 1'b0, 1'b1, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SH");   // sh x2, 0(x1)
        verifica({7'd0, 5'd2, 5'd1, 3'b010, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_S, 1'b0, 1'b1, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "SW");   // sw x2, 0(x1)
        // ---- Desvios: beq bne blt bge bltu bgeu
        verifica({7'd0, 5'd2, 5'd1, 3'b000, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BEQ");   // beq x1, x2, 0
        verifica({7'd0, 5'd2, 5'd1, 3'b001, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BNE");   // bne x1, x2, 0
        verifica({7'd0, 5'd2, 5'd1, 3'b100, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BLT");   // blt x1, x2, 0
        verifica({7'd0, 5'd2, 5'd1, 3'b101, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BGE");   // bge x1, x2, 0
        verifica({7'd0, 5'd2, 5'd1, 3'b110, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BLTU");   // bltu x1, x2, 0
        verifica({7'd0, 5'd2, 5'd1, 3'b111, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_B, 1'b0, 1'b0, `WB_ALU, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "BGEU");   // bgeu x1, x2, 0
        // ---- lui, auipc, jal, jalr
        verifica({20'h12345, 5'd3, `OP_LUI},
                 {1'b1, `ASEL_ZERO, `BSEL_IMM, `ALU_ADD, `IMM_U, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "LUI");   // lui x3, 0x12345
        verifica({20'h12345, 5'd3, `OP_AUIPC},
                 {1'b1, `ASEL_PC, `BSEL_IMM, `ALU_ADD, `IMM_U, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "AUIPC");   // auipc x3, 0x12345
        verifica({20'h10, 5'd1, `OP_JAL},
                 {1'b1, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_J, 1'b0, 1'b0, `WB_PC4, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0}, "JAL");   // jal x1, 0x...
        verifica({12'd4, 5'd1, 3'b000, 5'd2, `OP_JALR},
                 {1'b1, `ASEL_RS1, `BSEL_IMM, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_PC4, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0}, "JALR");   // jalr x2, 4(x1)
        // ---- fence, ecall, ebreak
        verifica({4'b0000, 4'b1111, 4'b1111, 5'd0, 3'b000, 5'd0, `OP_FENCE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0}, "FENCE");   // fence iorw, iorw
        verifica(`INSTR_ECALL,
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0}, "ECALL");   // ecall
        verifica(`INSTR_EBREAK,
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0}, "EBREAK");   // ebreak
        // ---- Codificacoes ilegais: tudo no valor padrao e illegal = 1
        verifica({25'd0, 7'h7F},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_OPCODE");   // opcode 1111111 (inexistente)
        verifica({25'd0, 7'b0000000},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_ZERO");   // palavra 0x00000000
        verifica({7'b0100000, 5'd2, 5'd1, 3'b111, 5'd3, `OP_R},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_R_F7");   // funct7=0100000 com funct3=111
        verifica({7'b0000001, 5'd2, 5'd1, 3'b000, 5'd3, `OP_R},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_R_MUL");   // mul (funct7=0000001): ext. M
        verifica({7'b0100000, 5'd4, 5'd1, 3'b001, 5'd3, `OP_IMM},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_SLLI");   // slli com imm[11:5]=0100000
        verifica({7'b0000001, 5'd4, 5'd1, 3'b101, 5'd3, `OP_IMM},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_SRLI");   // srli com imm[11:5]=0000001
        verifica({12'd0, 5'd1, 3'b011, 5'd3, `OP_LOAD},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_LOAD_011");   // load funct3=011 (ld)
        verifica({12'd0, 5'd1, 3'b110, 5'd3, `OP_LOAD},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_LOAD_110");   // load funct3=110 (lwu)
        verifica({7'd0, 5'd2, 5'd1, 3'b011, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_STORE_011");   // store funct3=011 (sd)
        verifica({7'd0, 5'd2, 5'd1, 3'b100, 5'd4, `OP_STORE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_STORE_100");   // store funct3=100
        verifica({7'd0, 5'd2, 5'd1, 3'b010, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_BR_010");   // branch funct3=010
        verifica({7'd0, 5'd2, 5'd1, 3'b011, 5'd4, `OP_BRANCH},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_BR_011");   // branch funct3=011
        verifica({12'd0, 5'd1, 3'b001, 5'd2, `OP_JALR},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_JALR_F3");   // jalr com funct3=001
        verifica(32'h30002573,
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_CSR");   // csrrs x10, mstatus, x0
        verifica({12'd0, 5'd0, 3'b000, 5'd1, `OP_SYSTEM},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_ECALL_RD");   // ecall com rd=x1
        verifica({12'd0, 5'd0, 3'b001, 5'd0, `OP_FENCE},
                 {1'b0, `ASEL_RS1, `BSEL_RS2, `ALU_ADD, `IMM_I, 1'b0, 1'b0, `WB_ALU, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1}, "INV_FENCE_I");   // fence.i (funct3=001)
 
        if (erros == 0) $display("TESTE OK: tb_control (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_control (%0d de %0d)", erros, testes);
        $finish;
    end
 
endmodule
`default_nettype wire
 