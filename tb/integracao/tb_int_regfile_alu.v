`default_nettype none
`include "riscv_defs.vh"

module tb_int_regfile_alu;

    //eu tenho que fazer isso daqui:
    //ligue rd1 e rd2 à ALU e result de volta a wd.
    //são apenas instruções do tipo R.

    reg clk;
    reg rst;
    reg we;
    reg [4:0] rs1;
    reg [4:0] rs2;
    reg [4:0] rd;
    reg [3:0] alu_op;

    wire [31:0] rd1;
    wire [31:0] rd2;
    wire [31:0] alu_result;

    integer erros;

    reg modo_i; //apenas para me ajudar a carregar os valores de forma mais rápidos. 
    reg [31:0] valor;

    wire [31:0] alu_b;
    assign alu_b = modo_i ? valor : rd2; //apenas para me ajudar a carregar os valores.


    // Instanciação do Banco de Registradores
    
    regfile u_regfile (
        .clk(clk),
        .rst(rst),        // síncrono, ativo em 1
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(alu_result), 
        .rd1(rd1),
        .rd2(rd2)
    );

    

    // Instanciação da ALU ligada diretamente às saídas rd1 e rd2
    alu u_alu (
        .a(rd1),
        .b(alu_b),
        .alu_op(alu_op),     // ALU_ADD, ALU_SUB, ... (riscv_defs.vh)
        .result(alu_result)
    );

    // Relógio de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    //vou fazer a mesma coisa que o professor fez no test para a cpu
    //vou fazer as funções e depois só jogo os parâmetros dentro.

    // aqui vai ser para carregar um valor no registrador.

    //aqui eu dó vou carregar um valor em um determinado registrador.

    task carregar_reg;
        input [4:0]  reg_idx;
        input [31:0] imm_dado;
        begin
            @(negedge clk);
            modo_i = 1'b1;
            valor = imm_dado;
            rs1 = 5'd0;
            rd = reg_idx;
            alu_op = `ALU_ADD;
            we = 1'b1;
            @(posedge clk);
            #1;
            we = 1'b0;
            modo_i = 1'b0;
            valor = 32'd0;
        end
    endtask

    // aqui eu vou executar uma instrução que deve ser passado o ALuop e o que mais for necessário.

    task exec_r;
        input [3:0] op;
        input [4:0] r_dest;
        input [4:0] r_src1;
        input [4:0] r_src2;
        begin
            @(negedge clk);
            alu_op = op;
            rs1 = r_src1;
            rs2 = r_src2;
            rd = r_dest;
            we = 1'b1;
            @(posedge clk);
            #1;
            we = 1'b0;
        end
    endtask

    // aqui eu vou conferir se o valor que foi salvo no registradro foi o mesmo.

    task verificar_reg;
        input [4:0] reg_idx;
        input [31:0] esperado;
        begin
            rs1 = reg_idx;
            #1;
            if (rd1 !== esperado) begin
                $display("FALHOU: x%0d = 0x%08h (esperado: 0x%08h)", reg_idx, rd1, esperado);
                erros = erros + 1;
            end
        end
    endtask

    initial begin

        //é aqui abaixo de fato começa as coisas.
        
        modo_i = 1'b0;
        valor = 32'd0;
        erros = 0;
        rst = 1'b1;
        we = 1'b0;
        rs1 = 5'd0;
        rs2 = 5'd0;
        rd = 5'd0;
        alu_op = `ALU_ADD;

        // os pulsos de reset.
        @(posedge clk);
        #1;
        rst = 1'b0;

        // 1. Ccarregando os valores:
        carregar_reg(5'd1, 32'd25);          // x1 = 25
        carregar_reg(5'd2, 32'd10);          // x2 = 10
        carregar_reg(5'd3, 32'd2);           // x3 = 2 (fator de deslocamento)
        carregar_reg(5'd4, 32'hFFFF_FF80);   // x4 = -128 (para validar extensão de sinal no SRA)

        // 2. uma ruma de instrução. no começo já está falando qual instrução é.
        exec_r(`ALU_ADD, 5'd5, 5'd1, 5'd2);  // x5 = x1 + x2  = 25 + 10 = 35
        exec_r(`ALU_SUB, 5'd6, 5'd5, 5'd1);  // x6 = x5 - x1  = 35 - 25 = 10
        exec_r(`ALU_SLL, 5'd7, 5'd6, 5'd3);  // x7 = x6 << x3 = 10 << 2 = 40
        exec_r(`ALU_SRA, 5'd8, 5'd4, 5'd3);  // x8 = x4 >>> x3 = -128 >>> 2 = -32 (0xFFFFFFE0)
        exec_r(`ALU_ADD, 5'd0, 5'd5, 5'd7);  // x0 = x5 + x7 (escrita em x0 deve ser ignorada)

        // 3. vou conferir como estão eles.
        verificar_reg(5'd0, 32'd0);
        verificar_reg(5'd1, 32'd25);
        verificar_reg(5'd2, 32'd10);
        verificar_reg(5'd3, 32'd2);
        verificar_reg(5'd4, 32'hFFFF_FF80);
        verificar_reg(5'd5, 32'd35);
        verificar_reg(5'd6, 32'd10);
        verificar_reg(5'd7, 32'd40);
        verificar_reg(5'd8, 32'hFFFF_FFE0);

        if (erros == 0)
            $display("TESTE OK");
        else
            $display("FALHOU com %0d erro(s).", erros);

        $finish;
    end

endmodule