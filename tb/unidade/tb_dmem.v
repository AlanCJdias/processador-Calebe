`include "riscv_defs.vh"

module tb_dmem;

    reg         clk;
    reg         we;
    reg  [3:0]  be;
    reg  [31:0] addr;
    reg  [31:0] wdata;
    wire [31:0] rdata;

    integer errors = 0;

    dmem dut (
        .clk   (clk),
        .we    (we),
        .be    (be),
        .addr  (addr),
        .wdata (wdata),
        .rdata (rdata)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/tb_dmem.vcd");
        $dumpvars(0, tb_dmem);

        we    = 0;
        be    = 4'b0000;
        addr  = 32'h00002000;
        wdata = 32'd0;

        // 1. Escrita de palavra inteira (SW: be = 4'b1111) no endereço 0x2000 (mem[0])
        we    = 1;
        be    = 4'b1111;
        addr  = 32'h00002000;
        wdata = 32'h11223344;
        @(posedge clk);
        #1;
        we = 0;
        #1;
        if (rdata !== 32'h11223344) begin
            $display("[FAIL] SW 0x2000: esperado 0x11223344, obtido 0x%08h", rdata);
            errors = errors + 1;
        end

        // 2. Escrita de byte individual (SB: be = 4'b0010 -> altera só bits [15:8])
        we    = 1;
        be    = 4'b0010;
        wdata = 32'hAABBCCDD; // deve gravar apenas 0xCC no byte 1
        @(posedge clk);
        #1;
        we = 0;
        #1;
        if (rdata !== 32'h1122CC44) begin
            $display("[FAIL] SB byte 1: esperado 0x1122CC44, obtido 0x%08h", rdata);
            errors = errors + 1;
        end

        // 3. Escrita de halfword superior (SH: be = 4'b1100 -> altera só bits [31:16])
        we    = 1;
        be    = 4'b1100;
        wdata = 32'hDEAD0000;
        @(posedge clk);
        #1;
        we = 0;
        #1;
        if (rdata !== 32'hDEADCC44) begin
            $display("[FAIL] SH upper: esperado 0xDEADCC44, obtido 0x%08h", rdata);
            errors = errors + 1;
        end

        // 4. Escrita em outro endereço (0x2004 -> mem[1]) e leitura combinacional
        we    = 1;
        be    = 4'b1111;
        addr  = 32'h00002004;
        wdata = 32'hCAFEBABE;
        @(posedge clk);
        #1;
        we = 0;

        // Alterna endereço e verifica leitura imediata sem borda de clock
        addr = 32'h00002000;
        #1;
        if (rdata !== 32'hDEADCC44) begin
            $display("[FAIL] Leitura combinacional 0x2000: esperado 0xDEADCC44, obtido 0x%08h", rdata);
            errors = errors + 1;
        end

        addr = 32'h00002004;
        #1;
        if (rdata !== 32'hCAFEBABE) begin
            $display("[FAIL] Leitura combinacional 0x2004: esperado 0xCAFEBABE, obtido 0x%08h", rdata);
            errors = errors + 1;
        end

        // 5. Escrita desabilitada (we = 0) não deve alterar a memória
        we    = 0;
        be    = 4'b1111;
        wdata = 32'h00000000;
        @(posedge clk);
        #1;
        if (rdata !== 32'hCAFEBABE) begin
            $display("[FAIL] Escrita com we=0 alterou 0x2004 para 0x%08h", rdata);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("TESTE OK: Todos os testes do tb_dmem passaram!");
        else
            $display("FALHOU: %0d erro(s) no tb_dmem.", errors);

        $finish;
    end

endmodule