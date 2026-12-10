// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  control.v -- ARQUIVO DO ALUNO (Passo 4)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================

`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module control (

    input  wire [31:0] instr,
    output reg         reg_write,
    output reg  [1:0]  asel,       // ASEL_RS1, ASEL_PC, ASEL_ZERO
    output reg         bsel,       // BSEL_RS2, BSEL_IMM
    output reg  [3:0]  alu_op,
    output reg  [2:0]  imm_sel,
    output reg         mem_read,
    output reg         mem_write,
    output reg  [1:0]  wb_sel,     // WB_ALU, WB_MEM, WB_PC4
    output reg         branch,
    output reg         jal,
    output reg         jalr,
    output reg         is_ecall,
    output reg         is_ebreak,
    output reg         illegal,

    output reg seletorMult //esse sinal será o responsável por fazer com que o módulo de multiplicação seja selecionado.

    //se eu quiser de fato implemetar a muitiplicação e divisão, eu terei que alterar aqui, coisa que o professor não permite.
    //eu poderia colocar o módulo na alu, mas isso deixaria ela muito grande e não é recomendado de fazer isso. 
    //fora que a ALU teria 18 funções apenas, e com isso eu teria que aumentar o tamanho do alu_op.
    //coisa que eu também não posso fazer.

    
);

    //eba, que legal fazer inumeros casos. de uma tabela que já foi completamente criada e é só copiar e colar.
    //eba!!!!!!!!!!!!!!!!!
    //quanta alegria!!!!!!!!!!!!!!!!!!!!!!!!

    
    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];  

    always @(*) begin
        
        reg_write = 1'b0; 
        seletorMult = 1'b0; //inicialmente é 0.
        asel = `ASEL_RS1; 
        bsel = `BSEL_RS2; 
        alu_op = `ALU_ADD;
        imm_sel = `IMM_I; 
        mem_read = 1'b0; 
        mem_write = 1'b0; 
        wb_sel = `WB_ALU;
        branch = 1'b0; 
        jal = 1'b0; 
        jalr = 1'b0;
        is_ecall = 1'b0; 
        is_ebreak = 1'b0; 
        illegal = 1'b1;

        //aqui via começar a incrível parte de olhar uma tabela :|

        case (opcode)

            //aqui é do tipo R
            `OP_R: begin
                //todos tem isso daqui:
                reg_write = 1'b1;
                asel      = `ASEL_RS1;
                bsel      = `BSEL_RS2;
                wb_sel    = `WB_ALU; //aqui eu vou mudar na frente, é só eu fazer com que a saída da ALU se comporte
                //conforme o resultado do seletor.
                illegal   = 1'b0;

                case (funct3)
                    3'b000: begin
                        if      (funct7 == 7'b0000000) alu_op = `ALU_ADD;
                        else if (funct7 == 7'b0100000) alu_op = `ALU_SUB;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1;//vai selecionar o multiplicador.
                        else                           illegal = 1'b1;
                    end
                    3'b001: begin
                        if (funct7 == 7'b0000000) alu_op = `ALU_SLL;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                      illegal = 1'b1;
                    end
                    3'b010: begin
                        if (funct7 == 7'b0000000) alu_op = `ALU_SLT;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                      illegal = 1'b1;
                    end
                    3'b011: begin
                        if (funct7 == 7'b0000000) alu_op = `ALU_SLTU;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                      illegal = 1'b1;
                    end
                    3'b100: begin
                        if (funct7 == 7'b0000000) alu_op = `ALU_XOR;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                      illegal = 1'b1;
                    end
                    3'b101: begin
                        if      (funct7 == 7'b0000000) alu_op = `ALU_SRL;
                        else if (funct7 == 7'b0100000) alu_op = `ALU_SRA;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                           illegal = 1'b1;
                    end
                    3'b110: begin
                        if (funct7 == 7'b0000000) alu_op = `ALU_OR;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                      illegal = 1'b1;
                    end
                    3'b111: begin
                        if (funct7 == 7'b0000000) alu_op = `ALU_AND;
                        else if (funct7 == 7'b0000001) seletorMult = 1'b1; //vai selecionar o multiplicador.
                        else                      illegal = 1'b1;
                    end
                endcase
            end

            // aqui são as do tipo I:

            `OP_IMM: begin
                reg_write = 1'b1;
                asel      = `ASEL_RS1;
                bsel      = `BSEL_IMM;
                imm_sel   = `IMM_I;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;

                case (funct3)
                    3'b000: alu_op = `ALU_ADD;   
                    3'b010: alu_op = `ALU_SLT;   
                    3'b011: alu_op = `ALU_SLTU;  
                    3'b100: alu_op = `ALU_XOR;   
                    3'b110: alu_op = `ALU_OR;   
                    3'b111: alu_op = `ALU_AND;   
                    3'b001: begin               
                        if (funct7 == 7'b0000000) alu_op = `ALU_SLL;
                        else                      illegal = 1'b1;
                    end
                    3'b101: begin               
                        if      (funct7 == 7'b0000000) alu_op = `ALU_SRL;
                        else if (funct7 == 7'b0100000) alu_op = `ALU_SRA;
                        else                           illegal = 1'b1;
                    end
                endcase
            end

            //aqui estão as de load.

            `OP_LOAD: begin
                case (funct3)
                    3'b000, 3'b001, 3'b010, 3'b100, 3'b101: begin
                        reg_write = 1'b1;
                        asel      = `ASEL_RS1;
                        bsel      = `BSEL_IMM;
                        alu_op    = `ALU_ADD;
                        imm_sel   = `IMM_I;
                        mem_read  = 1'b1;
                        wb_sel    = `WB_MEM;
                        illegal   = 1'b0;
                    end
                    default: illegal = 1'b1;
                endcase
            end

            // aqui estão as de store.

            `OP_STORE: begin
                case (funct3)
                    3'b000, 3'b001, 3'b010: begin
                        asel      = `ASEL_RS1;
                        bsel      = `BSEL_IMM;
                        alu_op    = `ALU_ADD;
                        imm_sel   = `IMM_S;
                        mem_write = 1'b1;
                        illegal   = 1'b0;
                    end
                    default: illegal = 1'b1;
                endcase
            end

            // Desvios.

            `OP_BRANCH: begin
                case (funct3)
                    3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111: begin
                        imm_sel = `IMM_B;
                        branch  = 1'b1;
                        illegal = 1'b0;
                    end
                    default: illegal = 1'b1;
                endcase
            end

            // lui

            `OP_LUI: begin
                reg_write = 1'b1;
                asel      = `ASEL_ZERO;
                bsel      = `BSEL_IMM;
                alu_op    = `ALU_ADD;
                imm_sel   = `IMM_U;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;
            end

            // auipc

            `OP_AUIPC: begin
                reg_write = 1'b1;
                asel      = `ASEL_PC;
                bsel      = `BSEL_IMM;
                alu_op    = `ALU_ADD;
                imm_sel   = `IMM_U;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;
            end

            // jal
            `OP_JAL: begin
                reg_write = 1'b1;
                imm_sel   = `IMM_J;
                wb_sel    = `WB_PC4;
                jal       = 1'b1;
                illegal   = 1'b0;
            end

            // jalr
            `OP_JALR: begin
                if (funct3 == 3'b000) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_IMM;
                    alu_op    = `ALU_ADD;
                    imm_sel   = `IMM_I;
                    wb_sel    = `WB_PC4;
                    jalr      = 1'b1;
                    illegal   = 1'b0;
                end
            end

            // ecall / ebreak: só valem com a palavra exata (rd, rs1 e imm fixos).
            // CSR e outras instruções de sistema continuam ilegais.

            `OP_SYSTEM: begin
                if (instr == `INSTR_ECALL) begin
                    is_ecall = 1'b1;
                    illegal  = 1'b0;
                end else if (instr == `INSTR_EBREAK) begin
                    is_ebreak = 1'b1;
                    illegal   = 1'b0;
                end
            end

            // fence: nop (nada a ordenar num núcleo único de ciclo único)
            `OP_FENCE: begin
                if (funct3 == 3'b000) illegal = 1'b0;
            end

            7'b0001011: begin 
                //aqui ficará a minha instrução, a MULA.
                //é um opcode customizável.

                reg_write = 1'b1;
                asel      = `ASEL_RS1;
                bsel      = `BSEL_IMM;
                imm_sel   = `IMM_I; 
                //vai usar a forma de estender normal.
                wb_sel    = `WB_ALU; 
                //ele vai escolher o resultado.
                //a parte do resultado eu irei tratar no riscv_cpu.v.
                illegal   = 1'b0;
                seletorMult = 1'b1; 
                //todos devem usar a módulo de multiplicação.

                //é só fazer isso, como a entrada já vai do imediato
                //passo o funct3 normal para o módulo de multiplicação.
            end

            default: illegal = 1'b1;   // opcode desconhecido
        endcase

        //se for ilegal, nada acontece.

        if (illegal) begin
            seletorMult = 1'b0;
            reg_write = 1'b0; 
            asel = `ASEL_RS1; 
            bsel = `BSEL_RS2; 
            alu_op = `ALU_ADD;
            imm_sel = `IMM_I; 
            mem_read = 1'b0; 
            mem_write = 1'b0; 
            wb_sel = `WB_ALU;
            branch = 1'b0; 
            jal = 1'b0; 
            jalr = 1'b0;
            is_ecall = 1'b0; 
            is_ebreak = 1'b0;
        end
    end

endmodule
`default_nettype wire
