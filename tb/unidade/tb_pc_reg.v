`include "riscv_defs.vh"

module tb_pc_reg;

    reg         clk;
    reg         rst;
    reg         en;
    reg  [31:0] next_pc;
    wire [31:0] pc;

    integer errors = 0;

    pc_reg dut (
        .clk     (clk),
        .rst     (rst),
        .en      (en),
        .next_pc (next_pc),
        .pc      (pc)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/tb_pc_reg.vcd");
        $dumpvars(0, tb_pc_reg);

        // 1. Reset síncrono deve zerar pc mesmo com en=1 e next_pc != 0
        rst     = 1;
        en      = 1;
        next_pc = 32'h00000100;
        @(posedge clk);
        #1;
        if (pc !== 32'd0) begin
            $display("[FAIL] Reset: esperado 0x00000000, obtido 0x%08h", pc);
            errors = errors + 1;
        end

        // 2. Atualização normal na borda quando en = 1
        rst     = 0;
        en      = 1;
        next_pc = 32'h00000004;
        @(posedge clk);
        #1;
        if (pc !== 32'h00000004) begin
            $display("[FAIL] Update (en=1): esperado 0x00000004, obtido 0x%08h", pc);
            errors = errors + 1;
        end

        next_pc = 32'h00000008;
        @(posedge clk);
        #1;
        if (pc !== 32'h00000008) begin
            $display("[FAIL] Update 2 (en=1): esperado 0x00000008, obtido 0x%08h", pc);
            errors = errors + 1;
        end

        // 3. Stall / Hold quando en = 0 (deve manter 0x00000008)
        en      = 0;
        next_pc = 32'h000000FF;
        @(posedge clk);
        #1;
        if (pc !== 32'h00000008) begin
            $display("[FAIL] Hold (en=0): esperado 0x00000008, obtido 0x%08h", pc);
            errors = errors + 1;
        end

        // 4. Novo reset após avanço do PC
        rst = 1;
        @(posedge clk);
        #1;
        if (pc !== 32'd0) begin
            $display("[FAIL] Segundo reset: esperado 0x00000000, obtido 0x%08h", pc);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("TESTE OK: Todos os testes do tb_pc_reg passaram!");
        else
            $display("FALHOU: %0d erro(s) no tb_pc_reg.", errors);

        $finish;
    end

endmodule