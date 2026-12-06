`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  op;
    wire [31:0] y;
    integer erros = 0, testes = 0, i;

    alu dut (.a(a), .b(b), .alu_op(op), .result(y)); //apenas a instancia. como é so a alu, vou deixar só nessa linha.

    //só uma função de verificação:

    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (y !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: a=%h b=%h op=%0d -> %h (esperado %h)", nome, a, b, op, y, esperado);
            end
        end
    endtask

    initial begin
        // 1) Casos dirigidos: bordas e pegadinhas das 10 operações

        //vou deixar organizado pq nos testes tava dando errado. 
        //ver onde eu estava errando.
        //formato: 
        //a = 32'h7FFFFFFF; b = 32'd1;        verifica(32'h80000000, "add overflow pos");
        //só trocar os valores.
        
        op = `ALU_ADD;
        a = 32'd0;        b = 32'd0;        verifica(32'd0,        "add zero");
        a = 32'h7FFFFFFF; b = 32'd1;        verifica(32'h80000000, "add overflow pos");
        a = 32'h80000000; b = 32'h80000000; verifica(32'd0,        "add overflow neg");
        a = 32'hFFFFFFFF; b = 32'd1;        verifica(32'd0,        "add -1 + 1");

        op = `ALU_SUB;
        a = 32'd0;        b = 32'd1;        verifica(32'hFFFFFFFF, "sub 0 - 1");
        a = 32'h80000000; b = 32'd1;        verifica(32'h7FFFFFFF, "sub underflow");
        a = 32'h7FFFFFFF; b = 32'hFFFFFFFF; verifica(32'h80000000, "sub max - (-1)");

        op = `ALU_AND;
        a = 32'hF0F055AA; b = 32'h0FF0AA55; verifica(32'h00F00000, "and mascara");
        op = `ALU_OR;
        a = 32'hF0F055AA; b = 32'h0FF0AA55; verifica(32'hFFF0FFFF, "or mascara");
        op = `ALU_XOR;
        a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; verifica(32'd0,        "xor iguais");
        a = 32'h80000000; b = 32'h7FFFFFFF; verifica(32'hFFFFFFFF, "xor opostos");

        // Deslocamentos 0, 31 e 35 (ignora b[31:5])
        op = `ALU_SLL;
        a = 32'd1;        b = 32'd0;        verifica(32'd1,        "sll 0");
        a = 32'd1;        b = 32'd31;       verifica(32'h80000000, "sll 31");
        a = 32'd1;        b = 32'd35;       verifica(32'd8,        "sll 35");

        op = `ALU_SRL;
        a = 32'h80000000; b = 32'd0;        verifica(32'h80000000, "srl 0");
        a = 32'h80000000; b = 32'd31;       verifica(32'd1,        "srl 31");
        a = 32'h80000000; b = 32'd35;       verifica(32'h10000000, "srl 35");

        op = `ALU_SRA;
        a = 32'hFFFFFFF9; b = 32'd3;        verifica(32'hFFFFFFFF, "sra negativo");
        a = 32'h80000000; b = 32'd0;        verifica(32'h80000000, "sra 0");
        a = 32'h80000000; b = 32'd31;       verifica(32'hFFFFFFFF, "sra 31 neg");
        a = 32'h80000000; b = 32'd35;       verifica(32'hF0000000, "sra 35 neg");
        a = 32'h7FFFFFFF; b = 32'd31;       verifica(32'd0,        "sra 31 pos");

        op = `ALU_SLT;
        a = 32'hFFFFFFFF; b = 32'd1;        verifica(32'd1,        "slt -1 < 1");
        a = 32'd1;        b = 32'hFFFFFFFF; verifica(32'd0,        "slt 1 < -1");
        a = 32'h80000000; b = 32'h7FFFFFFF; verifica(32'd1,        "slt min < max");
        a = 32'd5;        b = 32'd5;        verifica(32'd0,        "slt iguais");

        op = `ALU_SLTU;
        a = 32'hFFFFFFFF; b = 32'd1;        verifica(32'd0,        "sltu max_u < 1");
        a = 32'd1;        b = 32'hFFFFFFFF; verifica(32'd1,        "sltu 1 < max_u");
        a = 32'h80000000; b = 32'h7FFFFFFF; verifica(32'd0,        "sltu 0x80000000 < 0x7fffffff");
        a = 32'd0;        b = 32'd0;        verifica(32'd0,        "sltu 0 < 0");

        // 2) Casos aleatórios: 1.000 vetores por operação
        for (i = 0; i < 1000; i = i + 1) begin
            a = $urandom; b = $urandom; op = `ALU_ADD;
            verifica(a + b, "add aleatorio");

            a = $urandom; b = $urandom; op = `ALU_SUB;
            verifica(a - b, "sub aleatorio");

            a = $urandom; b = $urandom; op = `ALU_AND;
            verifica(a & b, "and aleatorio");

            a = $urandom; b = $urandom; op = `ALU_OR;
            verifica(a | b, "or aleatorio");

            a = $urandom; b = $urandom; op = `ALU_XOR;
            verifica(a ^ b, "xor aleatorio");

            a = $urandom; b = $urandom; op = `ALU_SLL;
            verifica(a << b[4:0], "sll aleatorio");

            a = $urandom; b = $urandom; op = `ALU_SRL;
            verifica(a >> b[4:0], "srl aleatorio");

            a = $urandom; b = $urandom; op = `ALU_SRA;
            verifica($signed(a) >>> b[4:0], "sra aleatorio");

            a = $urandom; b = $urandom; op = `ALU_SLT;
            verifica(($signed(a) < $signed(b)) ? 32'd1 : 32'd0, "slt aleatorio");

            a = $urandom; b = $urandom; op = `ALU_SLTU;
            verifica((a < b) ? 32'd1 : 32'd0, "sltu aleatorio");
        end

        if (erros == 0) $display("TESTE OK: tb_alu (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_alu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
`default_nettype wire