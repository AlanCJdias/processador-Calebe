`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_multDiv;
    reg  [31:0] rd1;
    reg  [31:0] rd2;
    reg  [2:0]  funct3;
    wire [31:0] resultado;

    reg  [31:0] exp_res;
    integer     erros;
    integer     total;

    multDiv dut (
        .rd1(rd1),
        .rd2(rd2),
        .funct3(funct3),
        .resultado(resultado)
    );

    function [31:0] ref_rv32m(
        input [31:0] a,
        input [31:0] b,
        input [2:0]  f3
    );
        reg signed [31:0] sa, sb;
        reg signed [63:0] sa64, sb64, prod_ss, prod_su;
        reg        [63:0] ua64, ub64, prod_uu;
        begin
            sa   = a;
            sb   = b;
            sa64 = sa;
            sb64 = sb;
            ua64 = {32'b0, a};
            ub64 = {32'b0, b};

            prod_ss = sa64 * sb64;
            prod_su = sa64 * ub64;
            prod_uu = ua64 * ub64;

            case (f3)
                3'b000: ref_rv32m = prod_ss[31:0];
                3'b001: ref_rv32m = prod_ss[63:32];
                3'b010: ref_rv32m = prod_su[63:32];
                3'b011: ref_rv32m = prod_uu[63:32];
                3'b100: begin
                    if (sb == 32'sd0)
                        ref_rv32m = 32'hffffffff;
                    else if (sa == 32'sh80000000 && sb == -32'sd1)
                        ref_rv32m = 32'h80000000;
                    else
                        ref_rv32m = sa / sb;
                end
                3'b101: begin
                    if (b == 32'd0)
                        ref_rv32m = 32'hffffffff;
                    else
                        ref_rv32m = a / b;
                end
                3'b110: begin
                    if (sb == 32'sd0)
                        ref_rv32m = a;
                    else if (sa == 32'sh80000000 && sb == -32'sd1)
                        ref_rv32m = 32'd0;
                    else
                        ref_rv32m = sa % sb;
                end
                3'b111: begin
                    if (b == 32'd0)
                        ref_rv32m = a;
                    else
                        ref_rv32m = a % b;
                end
                default: ref_rv32m = 32'd0;
            endcase
        end
    endfunction

    task aplicar_caso(
        input [31:0] a,
        input [31:0] b,
        input [2:0]  f3
    );
        begin
            rd1    = a;
            rd2    = b;
            funct3 = f3;
            #1;
            exp_res = ref_rv32m(a, b, f3);
            total   = total + 1;
            if (resultado !== exp_res) begin
                erros = erros + 1;
                $display("FAIL [caso %0d] funct3=%b obtido=0x%08h esperado=0x%08h",
                         total, f3, resultado, exp_res);
            end
        end
    endtask

    initial begin
        erros  = 0;
        total  = 0;
        rd1    = 32'd0;
        rd2    = 32'd0;
        funct3 = 3'b000;
        #1;

        aplicar_caso(32'd12,       32'd5,        3'b000);
        aplicar_caso(-32'sd12,     32'd5,        3'b000);
        aplicar_caso(32'h00010000, 32'h00010000, 3'b001);
        aplicar_caso(-32'sd100000, 32'sd50000,   3'b001);
        aplicar_caso(-32'sd100000, 32'd50000,    3'b010);
        aplicar_caso(32'h80000000, 32'h00000002, 3'b010);
        aplicar_caso(32'hffff0000, 32'h00000010, 3'b011);
        aplicar_caso(32'hffffffff, 32'hffffffff, 3'b011);

        aplicar_caso(32'sd100,     32'sd7,       3'b100);
        aplicar_caso(-32'sd100,    32'sd7,       3'b100);
        aplicar_caso(32'd100,      32'd7,        3'b101);
        aplicar_caso(32'hffffffff, 32'd2,        3'b101);
        aplicar_caso(32'sd100,     32'sd7,       3'b110);
        aplicar_caso(-32'sd100,    32'sd7,       3'b110);
        aplicar_caso(32'd100,      32'd7,        3'b111);
        aplicar_caso(32'hffffffff, 32'd10,       3'b111);

        aplicar_caso(32'h12345678, 32'd0,        3'b100);
        aplicar_caso(32'h12345678, 32'd0,        3'b101);
        aplicar_caso(32'h12345678, 32'd0,        3'b110);
        aplicar_caso(32'h12345678, 32'd0,        3'b111);
        aplicar_caso(32'h80000000, -32'sd1,      3'b100);
        aplicar_caso(32'h80000000, -32'sd1,      3'b110);

        if (erros == 0)
            $display("TESTE OK");
        else
            $display("FALHOU");

        $finish;
    end
endmodule