`default_nettype none
`include "riscv_defs.vh"

module tb_int_execucao;

    //conecte control + immgen +
    //regfile + muxes A/B + ALU + mux de write-back (opções ALU e PC4, com pc fixo no testbench). Forneça
    //instruções de máquina diretamente, uma por ciclo (tipo R, tipo I, lui e auipc), e confira o banco após cada
    //borda. É aqui que a tabela de controle encontra o datapath.

    //quer pouca coisa, em uma semana, graças a Deus.

    //unidade de controle e pcs.

    reg [31:0] pc;
    wire [31:0] pc_plus_4;
    //tem que ter para poder fazr o pc + 4.


    reg [31:0] instr;
    wire         reg_write;
    wire  [1:0]  asel;       // ASEL_RS1, ASEL_PC, ASEL_ZERO
    wire         bsel;       // BSEL_RS2, BSEL_IMM
    wire  [3:0]  alu_op;
    wire  [2:0]  imm_sel;
    wire         mem_read;
    wire         mem_write;
    wire  [1:0]  wb_sel;     // WB_ALU, WB_MEM, WB_PC4
    wire         branch;
    wire         jal;
    wire         jalr;
    wire         is_ecall;
    wire         is_ebreak;
    wire         illegal;

    //extensor de imediato:
    wire  [31:0] imm;

    //banco de registradores:
    reg        clk;
    reg        rst;        // síncrono, ativo em 1
    wire        we;
    wire [4:0]  rs1;
    wire [4:0]  rs2;
    wire [4:0]  rd;
    reg [31:0] wd; //vou por como reg para facilitar minha via e fazer um case.
    wire [31:0] rd1;
    wire [31:0] rd2;

    //alu:

    reg [31:0] a;
    reg [31:0] b;
    wire  [31:0] result;

    integer erros;

    assign pc_plus_4 = pc + 32'd4;

    // Instanciação da Unidade de Controle

    //única entrada aqui é a instrução.

    control u_control (
        .instr(instr),
        .reg_write(reg_write),
        .asel(asel),       // ASEL_RS1, ASEL_PC, ASEL_ZERO
        .bsel(bsel),       // BSEL_RS2, BSEL_IMM
        .alu_op(alu_op),
        .imm_sel(imm_sel),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .wb_sel(wb_sel),     // WB_ALU, WB_MEM, WB_PC4
        .branch(branch),
        .jal(jal),
        .jalr(jalr),
        .is_ecall(is_ecall),
        .is_ebreak(is_ebreak),
        .illegal(illegal)
    );

    // Instanciação do Gerador de Imediatos
    immgen u_immgen (
        .instr(instr),
        .imm_sel(imm_sel),    // IMM_I, IMM_S, IMM_B, IMM_U, IMM_J
        .imm(imm)
    );

    // Instanciação do Banco de Registradores.

    // tenho que fazer o mux de wd:
    
    always @(*) begin
        case (wb_sel)
            `WB_ALU: wd = result;
            `WB_MEM: wd =  32'b0; //aqui não vai passar nada pq não tem o banco de memória instancido 
            `WB_PC4: wd = pc_plus_4;
            default: wd = 32'd0;
        endcase
    end

    regfile u_regfile (
        .clk(clk),
        .rst(rst),
        .we(reg_write && !illegal), 
        .rs1(instr[19:15]),
        .rs2(instr[24:20]),
        .rd(instr[11:7]),
        .wd(wd), //aqui está o dado que seria salvo.
        .rd1(rd1),
        .rd2(rd2)
    );

    // multiplexadores usando as definições do professor.

    always @(*) begin
        case (asel)
            `ASEL_RS1:  a = rd1;
            `ASEL_PC: a = pc;
            `ASEL_ZERO: a = 32'd0;
            default: a =32'b0;
        endcase
    end

    always @(*) begin
        case (bsel)
            `BSEL_RS2:  b = rd2;
            `BSEL_IMM: b = imm;
            default: b = 32'b0;
        endcase
    end

    // Instanciação da ALU
    alu u_alu (
        .a(a), //vem dos multiplecadores de cima.
        .b(b),
        .alu_op(alu_op),     // ALU_ADD, ALU_SUB, ... (riscv_defs.vh)
        .result(result) //única saida
    );


    // Relógio de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Executa uma instrução de máquina por ciclo e verifica o registrador destino após a borda
    // novamente vou fazer igual aos arquivos do professor, vou fazer uma função qeu ferifica e executa.

    task executar_e_verificar;
        input [31:0]  inst_maq;
        input [4:0]   reg_check;
        input [31:0]  esperado;
        input [127:0] nome;
        begin
            @(negedge clk);
            instr = inst_maq;
            @(posedge clk);
            #1;
            // Aponta rs1 na instrução NOP (addi x0, x0, 0) para ler o registrador escrito
            instr = {12'd0, reg_check, 3'b000, 5'd0, `OP_IMM};
            #1;
            if (rd1 !== esperado) begin
                $display("FALHOU [%0s]: x%0d = 0x%08h (esperado: 0x%08h)", nome, reg_check, rd1, esperado);
                erros = erros + 1;
            end
        end
    endtask

    initial begin
        erros = 0;
        rst   = 1'b1;
        pc    = 32'h0000_1000;          // PC fixo no testbench
        instr = 32'h0000_0013;          // NOP (addi x0, x0, 0)

        @(posedge clk);
        #1;
        rst = 1'b0;

        // 1. Tipo-I: addi x1, x0, 15  -> x1 = 15 (0x0000000F)
        executar_e_verificar(32'h00F0_0093, 5'd1, 32'd15, "addi x1,x0,15");

        // 2. Tipo-I (negativo): addi x2, x0, -5 -> x2 = -5 (0xFFFFFFFB)
        executar_e_verificar(32'hFFB0_0113, 5'd2, 32'hFFFF_FFFB, "addi x2,x0,-5");

        // 3. Tipo-U (LUI): lui x3, 0x12345 -> x3 = 0x12345000
        executar_e_verificar(32'h1234_51B7, 5'd3, 32'h1234_5000, "lui x3,0x12345");

        // 4. Tipo-U (AUIPC): auipc x4, 0x00002 -> x4 = PC (0x1000) + 0x2000 = 0x00003000
        executar_e_verificar(32'h0000_2217, 5'd4, 32'h0000_3000, "auipc x4,2");

        // 5. Tipo-R (ADD): add x5, x1, x2 -> x5 = 15 + (-5) = 10 (0x0000000A)
        executar_e_verificar(32'h0020_82B3, 5'd5, 32'd10, "add x5,x1,x2");

        // 6. Tipo-R (SUB): sub x6, x1, x2 -> x6 = 15 - (-5) = 20 (0x00000014)
        executar_e_verificar(32'h4020_8333, 5'd6, 32'd20, "sub x6,x1,x2");

        // 7. Tipo-I (ORI): ori x7, x3, 0x0AB -> x7 = 0x12345000 | 0xAB = 0x123450AB
        executar_e_verificar(32'h0AB1_E393, 5'd7, 32'h1234_50AB, "ori x7,x3,0xAB");

        // 8. Tipo-I (SLLI): slli x8, x5, 3 -> x8 = 10 << 3 = 80 (0x00000050)
        executar_e_verificar(32'h0032_9413, 5'd8, 32'd80, "slli x8,x5,3");

        if (erros == 0)
            $display("TESTE OK");
        else
            $display("FALHOU com %0d erro(s).", erros);

        $finish;
    end

endmodule