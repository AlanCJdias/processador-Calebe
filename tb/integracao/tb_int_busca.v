`default_nettype none
`include "riscv_defs.vh"

module tb_int_busca;

    // pc_reg + imem + next_pc + branch_unit
    // Sinais dirigidos pelo testbench (controle, imediatos, operandos e clock/reset)
    reg         clk;
    reg         rst;
    reg         en;
    reg  [31:0] imm;
    reg  [31:0] alu_result;
    reg         branch;
    reg         jal;
    reg         jalr;
    reg  [31:0] a;
    reg  [31:0] b;
    reg  [2:0]  funct3;

    // Sinais observados dos módulos
    wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] pc_plus4;
    wire [31:0] instr;
    wire        fault;
    wire        take;

    integer erros;

    pc_reg u_pc (
        .clk(clk),
        .rst(rst),
        .en(en),
        .next_pc(next_pc),
        .pc(pc)
    );

    imem u_imem (
        .addr(pc),
        .instr(instr),
        .fault(fault)
    );

    // Sem immgen neste teste: 'imm' e os sinais de controle são forçados no testbench
    next_pc u_next_pc (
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

    branch_unit u_branch (
        .a(a),
        .b(b),
        .funct3(funct3),
        .take(take)
    );

    // Relógio de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    wire imem_valid;
    assign imem_valid = ~fault;

    // Verifica PC, validade (!fault) e instrução buscada na IMEM
    task verificar_busca;
        input [31:0]      pc_esp;
        input [31:0]      instr_esp;
        input             valid_esp;
        input [8*32-1:0]  etapa;
        begin
            #1;
            if (pc !== pc_esp) begin
                $display("FALHOU [%0s]: pc = 0x%08h (esperado: 0x%08h)", etapa, pc, pc_esp);
                erros = erros + 1;
            end
            if (imem_valid !== valid_esp) begin
                $display("FALHOU [%0s]: imem_valid = %b (esperado: %b)", etapa, imem_valid, valid_esp);
                erros = erros + 1;
            end
            if (valid_esp && (instr !== instr_esp)) begin
                $display("FALHOU [%0s]: instr = 0x%08h (esperado: 0x%08h)", etapa, instr, instr_esp);
                erros = erros + 1;
            end
        end
    endtask

    initial begin
        erros      = 0;
        rst        = 1'b1;
        en         = 1'b1;
        branch     = 1'b0;
        jal        = 1'b0;
        jalr       = 1'b0;
        imm        = 32'd0;
        alu_result = 32'd0;
        a          = 32'd0;
        b          = 32'd0;
        funct3     = 3'b000; // BEQ

        // Pré-carrega instruções na IMEM para verificar a busca em cada endereço
        u_imem.mem[0]  = 32'h0010_0093; // 0x0000: addi x1, x0, 1
        u_imem.mem[1]  = 32'h0020_0113; // 0x0004: addi x2, x0, 2
        u_imem.mem[2]  = 32'h0011_0463; // 0x0008: beq  x2, x1, +8
        u_imem.mem[3]  = 32'h0000_0013; // 0x000C: nop
        u_imem.mem[4]  = 32'h00C0_00EF; // 0x0010: jal  x1, +12
        u_imem.mem[5]  = 32'hFF10_0193; // 0x0014: addi x3, x0, -15
        u_imem.mem[7]  = 32'h0002_8067; // 0x001C: jalr x0, x5, 0
        u_imem.mem[16] = 32'h0010_0073; // 0x0040: ebreak

        // 1. Reset: PC em 0x0000_0000
        @(posedge clk);
        verificar_busca(32'h0000_0000, 32'h0010_0093, 1'b1, "reset_pc0");

        @(negedge clk);
        rst = 1'b0;

        // 2. Avanço sequencial (0x0004)
        @(posedge clk);
        verificar_busca(32'h0000_0004, 32'h0020_0113, 1'b1, "seq_pc4");

        // 3. Avanço sequencial (0x0008)
        @(posedge clk);
        verificar_busca(32'h0000_0008, 32'h0011_0463, 1'b1, "seq_pc8");

        // 4. Branch NÃO tomado (a != b -> take=0 -> 0x000C)
        @(negedge clk);
        branch = 1'b1;
        a      = 32'd2;
        b      = 32'd1;
        imm    = 32'd16;
        @(posedge clk);
        verificar_busca(32'h0000_000C, 32'h0000_0013, 1'b1, "br_nao_tomado");

        // 5. Branch TOMADO à frente com imm=+8 (0x000C + 8 = 0x0014)
        @(negedge clk);
        branch = 1'b1;
        a      = 32'd5;
        b      = 32'd5;
        imm    = 32'd8;
        @(posedge clk);
        verificar_busca(32'h0000_0014, 32'hFF10_0193, 1'b1, "br_tom_frente");

        // 6. Branch TOMADO para trás com imm=-16 (0x0014 - 16 = 0x0004)
        @(negedge clk);
        branch = 1'b1;
        a      = 32'd7;
        b      = 32'd7;
        imm    = -32'd16;
        @(posedge clk);
        verificar_busca(32'h0000_0004, 32'h0020_0113, 1'b1, "br_tom_tras");

        // 7. JAL a partir de 0x0004 com imm=+24 -> 0x001C
        @(negedge clk);
        branch = 1'b0;
        jal    = 1'b1;
        imm    = 32'd24;
        @(posedge clk);
        verificar_busca(32'h0000_001C, 32'h0002_8067, 1'b1, "jal_0x1c");

        // 8. JALR com alu_result ímpar (0x0000_0041 & ~1 = 0x0000_0040)
        @(negedge clk);
        jal        = 1'b0;
        jalr       = 1'b1;
        alu_result = 32'h0000_0041;
        @(posedge clk);
        verificar_busca(32'h0000_0040, 32'h0010_0073, 1'b1, "jalr_par_0x40");

        // 9. Endereço fora do limite de texto (0x0000_2000 -> fault=1)
        @(negedge clk);
        jalr       = 1'b1;
        alu_result = 32'h0000_2000;
        @(posedge clk);
        verificar_busca(32'h0000_2000, 32'd0, 1'b0, "fora_text_last");

        if (erros == 0)
            $display("TESTE OK");
        else
            $display("FALHOU com %0d erro(s).", erros);

        $finish;
    end

endmodule