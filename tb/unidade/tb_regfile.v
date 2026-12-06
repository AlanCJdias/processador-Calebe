`include "riscv_defs.vh"

module tb_regfile;

    reg         clk;
    reg         rst;
    reg         we;
    reg  [4:0]  rs1;
    reg  [4:0]  rs2;
    reg  [4:0]  rd;
    reg  [31:0] wd;
    wire [31:0] rd1;
    wire [31:0] rd2;

    integer errors = 0;
    integer k;

    regfile dut (
        .clk (clk),
        .rst (rst),
        .we  (we),
        .rs1 (rs1),
        .rs2 (rs2),
        .rd  (rd),
        .wd  (wd),
        .rd1 (rd1),
        .rd2 (rd2)
    );

    // Clock de 10ns
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/tb_regfile.vcd");
        $dumpvars(0, tb_regfile);

        // 1. Testa reset síncrono (x2 = SP_INIT, x3 = GP_INIT, demais = 0)
        rst = 1;
        we  = 0;
        rs1 = 0;
        rs2 = 0;
        rd  = 0;
        wd  = 0;
        @(posedge clk);
        #1;
        rst = 0;

        for (k = 0; k < 32; k = k + 1) begin
            rs1 = k[4:0];
            #1;
            if (k == 2 && rd1 !== `SP_INIT) begin
                $display("[FAIL] Reset x2: esperado 0x%08h, obtido 0x%08h", `SP_INIT, rd1);
                errors = errors + 1;
            end else if (k == 3 && rd1 !== `GP_INIT) begin
                $display("[FAIL] Reset x3: esperado 0x%08h, obtido 0x%08h", `GP_INIT, rd1);
                errors = errors + 1;
            end else if (k != 2 && k != 3 && rd1 !== 32'd0) begin
                $display("[FAIL] Reset x%0d: esperado 0, obtido 0x%08h", k, rd1);
                errors = errors + 1;
            end
        end

        // 2. Testa escrita normal e leitura simultânea em rd1 e rd2
        we = 1;
        rd = 5'd5;
        wd = 32'hDEADBEEF;
        @(posedge clk);
        #1;

        rd = 5'd10;
        wd = 32'h12345678;
        @(posedge clk);
        #1;

        we  = 0;
        rs1 = 5'd5;
        rs2 = 5'd10;
        #1;
        if (rd1 !== 32'hDEADBEEF || rd2 !== 32'h12345678) begin
            $display("[FAIL] Leitura x5/x10: obtido rd1=0x%08h, rd2=0x%08h", rd1, rd2);
            errors = errors + 1;
        end

        // 3. Testa proteção de escrita em x0 (deve continuar 0)
        we  = 1;
        rd  = 5'd0;
        wd  = 32'hFFFFFFFF;
        @(posedge clk);
        #1;

        we  = 0;
        rs1 = 5'd0;
        #1;
        if (rd1 !== 32'd0) begin
            $display("[FAIL] Escrita em x0: esperado 0, obtido 0x%08h", rd1);
            errors = errors + 1;
        end

        // 4. Testa escrita desabilitada (we = 0)
        we  = 0;
        rd  = 5'd5;
        wd  = 32'hAAAAAAAA;
        @(posedge clk);
        #1;
        rs1 = 5'd5;
        #1;
        if (rd1 !== 32'hDEADBEEF) begin
            $display("[FAIL] Escrita com we=0 alterou x5 para 0x%08h", rd1);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("TESTE OK: Todos os testes do tb_regfile passaram!");
        else
            $display("FALHOU: %0d erro(s) no tb_regfile.", errors);

        $finish;
    end

endmodule