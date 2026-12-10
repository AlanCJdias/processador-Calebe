`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_multDiv;
    reg  [31:0] rd1, rd2;
    reg  [2:0]  funct3;
    wire [31:0] resultado;

    integer erros = 0;

    multDiv dut (
        .rd1(rd1),
        .rd2(rd2),
        .funct3(funct3),
        .resultado(resultado)
    );

    task testar(
        input [31:0] a,
        input [31:0] b,
        input [2:0]  f3,
        input [31:0] exp_val
    );
        begin
            rd1 = a; rd2 = b; funct3 = f3;
            #1;
            if (resultado !== exp_val) begin
                erros = erros + 1;
                $display("FAIL funct3=%b a=%h b=%h got=%h exp=%h", f3, a, b, resultado, exp_val);
            end
        end
    endtask

    initial begin
        // o sd é só para indicar sinal.
        // MUL (3'b000) e MULH/MULHSU/MULHU (3'b001..3'b011)
        testar(32'd12,        32'd5,         3'b000, 32'd60);
        testar(-32'sd12,      32'd5,         3'b000, -32'sd60);
        testar(32'h00010000,  32'h00010000, 3'b001, 32'h00000001);
        testar(-32'sd100000,  32'sd50000,   3'b001, -32'sd2);
        testar(-32'sd100000,  32'd50000,    3'b010, -32'sd2);
        testar(32'hffff0000,  32'h00000010, 3'b011, 32'h0000000f);

        // DIV/DIVU (3'b100, 3'b101) e REM/REMU (3'b110, 3'b111)
        testar(32'sd100,      32'sd7,       3'b100, 32'sd14);
        testar(32'd100,       32'd7,        3'b101, 32'd14);
        testar(32'sd100,      32'sd7,       3'b110, 32'sd2);
        testar(32'd100,       32'd7,        3'b111, 32'd2);

        // Casos especiais: divisão por 0 e overflow (-2^31 / -1)
        testar(32'h12345678,  32'd0,        3'b100, 32'hffffffff);
        testar(32'h12345678,  32'd0,        3'b101, 32'hffffffff);
        testar(32'h12345678,  32'd0,        3'b110, 32'h12345678);
        testar(32'h12345678,  32'd0,        3'b111, 32'h12345678);
        testar(32'h80000000,  -32'sd1,      3'b100, 32'h80000000);
        testar(32'h80000000,  -32'sd1,      3'b110, 32'd0);

        if (erros == 0) $display("TESTE OK: tb_multDiv (%0d verificacoes)");
        else            $display("FALHOU: tb_multDiv (%0d de %0d)", erros);
        $finish;
    end
endmodule