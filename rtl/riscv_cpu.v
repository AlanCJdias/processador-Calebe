// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  riscv_cpu.v -- ARQUIVO DO ALUNO (Passo 8)
//  Nome: Alan Cristian de Jesus Dias   Matrícula: 202500032763
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps
module riscv_cpu (
    input  wire        clk,
    input  wire        rst,
    output wire        halt_ecall,
    output wire        halt_ebreak,
    output wire        illegal,
    output wire        fault,
    output wire [31:0] dbg_pc,
    output wire [31:0] dbg_instr
);
    // TODO: topo ESTRUTURAL. Instancie os módulos com os nomes OBRIGATÓRIOS
    //   u_pc, u_imem, u_control, u_immgen, u_regfile, u_alu, u_branch,
    //   u_next, u_lsu, u_dmem
    // e ligue-os conforme a Figura 1 da especificação. Bloqueie as escritas
    // (banco, memória e PC) quando illegal ou fault = 1.
    //
    // As instâncias abaixo existem apenas para o kit compilar: complete as
    // ligações das portas.


    //primeiro vou definir todas as portas para cada módulo.
    //AHHHHHHHHHHHHHHHHHHHHHHHHHHH
    //EU ESTOU ERRANDO
    //TENHO QUE COLOCAR OS NEGÓCIOS AQUI.

    //tenho que separar a entrada do segundo registrador no multiplicador com um multiplexador.

    wire seletorMult; //adição da saída do control.

    wire [31:0] resultALU;
    wire [31:0] result;
    wire [31:0] load_data;
    wire [31:0] pcP4;
    wire [31:0] data;

    //como eles são usados antes, tenho que declarar eles antes também.

    //todos os wires necessários para o pc.
    wire [31:0] proximopc;
    wire [31:0] pc;
    wire en;
    assign en = !illegal && !fault; // quando um dos dois for um, en vai resultae em 0, o que impedirá o mudança do pc.

    // e ligue-os conforme a Figura 1 da especificação. Bloqueie as escritas
    // (banco, memória e PC) quando illegal ou fault = 1.
    pc_reg      u_pc      (
        .clk(clk),
        .rst(rst),
        .en(en ), //saída, como é apenas um bit, não preciso definir wire.
        //tem que definir o wire, betei.
        .next_pc(proximopc),//32 bits
        .pc(pc)//32 bits, saída
    );


    //todos os wire necessários para a instrução de memória.
    wire [31:0] instr;
    wire faultImem;

    imem        u_imem    (
        .addr(pc), //32 bits (vai buscar a instrução do endereço de pc.)
        .instr(instr),//32 bits, saída.
        .fault(faultImem) //1 único bit, saida.
    );


    //todos os wires necessários parar o controle.
    wire [1:0] asel;
    wire [3:0] alu_op;
    wire [2:0] imm_sel;
    wire [1:0] wb_sel;
    wire reg_write;
    wire bsel;
    wire mem_read;
    wire mem_write;
    wire branch;
    wire jal;
    wire jalr;
    wire is_ecall;
    wire is_ebreak;
    wire controlIllegal; //tava apenas illigal, mas aí dava problema com o sinal de baixo.


    control     u_control (
        .instr(instr), //unica entrada de 32 bits.
        .reg_write(reg_write),
        .asel(asel),       
        .bsel(bsel),       
        .alu_op(alu_op),
        .imm_sel(imm_sel),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .wb_sel(wb_sel),
        .branch(branch),
        .jal(jal),
        .jalr(jalr),
        .is_ecall(is_ecall),
        .is_ebreak(is_ebreak),
        .illegal(controlIllegal),
        .seletorMult(seletorMult) //mesmo nome.
    );


    //todos os wires necessários para isso.

    wire [31:0] valorextendido;

    immgen      u_immgen  (
        .instr(instr), //aqui é so a instruçãp
        .imm_sel(imm_sel),//aqui vem co controle.
        .imm(valorextendido)//única saida desse módulo.
    );


    //separando os dados:

    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [4:0] rd = instr[11:7];

    //todos os wire necessários.
    wire [31:0] rd1;
    wire [31:0] rd2;
    reg [31:0] wd;

    //tenho que fazer um multiplexador pra esse wd.

    always @(*) begin
        case (wb_sel) //vou ter que alterar para aquelas definições do professor.
            2'b00: wd = result;
            2'b01: wd = load_data;
            2'b10: wd = pcP4;
            default: wd = 32'd0;
        endcase
    end

    // e ligue-os conforme a Figura 1 da especificação. Bloqueie as escritas
    // (banco, memória e PC) quando illegal ou fault = 1.
    regfile     u_regfile (
        .clk(clk),
        .rst(rst),
        .we(reg_write && !illegal && !fault),//vem do controle.
        //esse !illegal && !fault é só para bloquear quando illegal ou fault = 1.
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );


    //todos os wires necessários:

    //eu preciso fazer o multiplexador para saber de onde irá vir os registradores.

    reg [31:0] a;

    always @(*) begin
        case (asel)
            2'd0: a = rd1;//aqui é o normal pega o registrador.
            2'd1: a = pc;//aqui ele vai pegar o pc
            2'd2: a = 32'd0; //pega o valor de 0.
            default: a = rd1;
        endcase
    end

    wire [31:0] b = bsel ? valorextendido : rd2;

    alu         u_alu     (
        .a(a),
        .b(b),
        .alu_op(alu_op),     // ALU_ADD, ALU_SUB, ... (riscv_defs.vh)
        .result(resultALU)
    );

    //vou por abaixo apenas para parecer que estão lado a lado.

    wire [31:0] saidaMultiDiv; //salva a saída do multiplicador.

    reg [31:0] entradaB;

    always @(*) begin
        case (bsel)
            `BSEL_RS2: entradaB = rd2;
            `BSEL_IMM: entradaB = valorextendido;
            default: entradaB = 32'd0;
        endcase
    end


    multDiv u_multDiv(

        .rd1(rd1), //sempre recebe rd1
        .rd2(entradaB),
        .funct3(instr[14:12]), // recebe ele separado da instrução.

        .resultado(saidaMultiDiv)
    ); //apenas está faltando o seletor do resultado.

    assign result = seletorMult ? saidaMultiDiv : resultALU;

    wire take;

    branch_unit u_branch  ( 
    //sempre compara os registradores, por  isso que tava dando erros.
    .a(rd1),
    .b(rd2),
    .funct3(instr[14:12]),
    .take(take) //aqui é uma saída.
    );


    next_pc     u_next    (
        .pc(pc), // 32 bits.
        .imm(valorextendido), // 32 bits.
        .alu_result(result), // 32 bits.
        .branch(branch),
        .take(take),
        .jal(jal),
        .jalr(jalr),
        .pc_plus4(pcP4), //saída 32b
        .next_pc(proximopc)//saída 32b
    );


    wire [3:0] dmem_be;
    wire [31:0] dmem_wdata;
    wire dmem_we;
    wire faultLsu;

    lsu         u_lsu     (

        .addr(result),
        .store_data(rd2),
        .funct3(instr[14:12]),

        .mem_read(mem_read && !faultImem && !controlIllegal),  //novamente, esse e o de baixo é apenas para 
        .mem_write(mem_write && !faultImem && !controlIllegal), // bloquear quando  illegal ou fault = 1.

        .dmem_rdata(data), //esse dauqi tem que vir da dmem,.
        .dmem_we(dmem_we),
        .dmem_be(dmem_be),  //saída apenas 32 bit.
        .dmem_wdata(dmem_wdata),    //saída apenas 32 bit.
        .load_data(load_data),  ///saída apenas 32 bit.
        .fault(faultLsu)   //saída apenas um bit. 

    );


    // e ligue-os conforme a Figura 1 da especificação. Bloqueie as escritas
    // (banco, memória e PC) quando illegal ou fault = 1.
    dmem        u_dmem    (
        .clk(clk),
        .we(dmem_we),
        .be(dmem_be),
        .addr(result),
        .wdata(dmem_wdata),
        .rdata(data)
    );

    //aqui eu vou ter que mudar.
    //se eu deixar assim, esses valores nunca irão mudar. 

    assign halt_ecall  = is_ecall && !faultImem;
    assign halt_ebreak = is_ebreak && !faultImem;
    assign illegal     = controlIllegal && !faultImem;
    assign fault       = faultImem || faultLsu;
    assign dbg_pc      = pc;
    assign dbg_instr   = instr;

endmodule
`default_nettype wire
