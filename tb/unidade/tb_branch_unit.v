`include "riscv_defs.vh"

module tb_branch_unit;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [2:0]  funct3;
    wire        take;

    integer errors = 0;

    branch_unit dut (
        .a      (a),
        .b      (b),
        .funct3 (funct3),
        .take   (take)
    );

    task check_br;
        input [127:0] name;
        input [2:0]   f3;
        input [31:0]  val_a;
        input [31:0]  val_b;
        input         exp_take;
        begin
            funct3 = f3;
            a      = val_a;
            b      = val_b;
            #5;
            if (take !== exp_take) begin
                $display("[FAIL] %0s (a=0x%08h, b=0x%08h): esperado %b, obtido %b",
                         name, val_a, val_b, exp_take, take);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("build/tb_branch_unit.vcd");
        $dumpvars(0, tb_branch_unit);

        // BEQ (3'b000)
        check_br("BEQ_TRUE",   3'b000, 32'd10,         32'd10,         1'b1);
        check_br("BEQ_FALSE",  3'b000, 32'd10,         32'd20,         1'b0);

        // BNE (3'b001)
        check_br("BNE_TRUE",   3'b001, 32'd10,         32'd20,         1'b1);
        check_br("BNE_FALSE",  3'b001, 32'd10,         32'd10,         1'b0);

        // BLT (3'b100) - comparação com sinal (-5 < 2 deve ser verdadeiro)
        check_br("BLT_NEG",    3'b100, -32'sd5,        32'sd2,         1'b1);
        check_br("BLT_EQ",     3'b100, 32'sd5,         32'sd5,         1'b0);

        // BGE (3'b101) - comparação com sinal (2 >= -5 e 5 >= 5)
        check_br("BGE_POS",    3'b101, 32'sd2,         -32'sd5,        1'b1);
        check_br("BGE_EQ",     3'b101, 32'sd5,         32'sd5,         1'b1);
        check_br("BGE_FALSE",  3'b101, -32'sd5,        32'sd2,         1'b0);

        // BLTU (3'b110) - comparação sem sinal (0xFFFFFFFF > 2, logo falso)
        check_br("BLTU_SIGN",  3'b110, 32'hFFFFFFFF,   32'd2,          1'b0);
        check_br("BLTU_TRUE",  3'b110, 32'd2,          32'hFFFFFFFF,   1'b1);

        // BGEU (3'b111) - comparação sem sinal
        check_br("BGEU_SIGN",  3'b111, 32'hFFFFFFFF,   32'd2,          1'b1);
        check_br("BGEU_FALSE", 3'b111, 32'd2,          32'hFFFFFFFF,   1'b0);

        // funct3 inválido (ex: 3'b010) não deve tomar desvio
        check_br("INV_F3",     3'b010, 32'd10,         32'd10,         1'b0);

        if (errors == 0)
            $display("TESTE OK: Todos os testes do tb_branch_unit passaram!");
        else
            $display("FALHOU: %0d erro(s) no tb_branch_unit.", errors);

        $finish;
    end

endmodule