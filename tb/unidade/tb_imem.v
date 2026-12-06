`include "riscv_defs.vh"

module tb_imem;

    reg  [31:0] addr;
    wire [31:0] instr;
    wire        fault;

    integer errors = 0;

    imem dut (
        .addr  (addr),
        .instr (instr),
        .fault (fault)
    );

    initial begin
        $dumpfile("build/tb_imem.vcd");
        $dumpvars(0, tb_imem);

        // Carrega instruções diretamente na memória interna do DUT
        dut.mem[0] = 32'h00500113; // addr 0x0000
        dut.mem[1] = 32'h00A00193; // addr 0x0004
        dut.mem[2] = 32'h003100B3; // addr 0x0008

        // 1. Leitura válida alinhada
        addr = 32'h00000000; #5;
        if (instr !== 32'h00500113 || fault !== 1'b0) begin
            $display("[FAIL] addr 0x0: instr=0x%08h, fault=%b", instr, fault);
            errors = errors + 1;
        end

        addr = 32'h00000008; #5;
        if (instr !== 32'h003100B3 || fault !== 1'b0) begin
            $display("[FAIL] addr 0x8: instr=0x%08h, fault=%b", instr, fault);
            errors = errors + 1;
        end

        // 2. Endereço desalinhado (addr[1:0] != 0) deve gerar fault = 1
        addr = 32'h00000002; #5;
        if (fault !== 1'b1) begin
            $display("[FAIL] Desalinhado 0x2 não gerou fault");
            errors = errors + 1;
        end

        // 3. Endereço acima de TEXT_LAST deve gerar fault = 1
        addr = `TEXT_LAST + 32'd4; #5;
        if (fault !== 1'b1) begin
            $display("[FAIL] Fora de faixa (> TEXT_LAST) não gerou fault");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("TESTE OK: Todos os testes do tb_imem passaram!");
        else
            $display("FALHOU: %0d erro(s) no tb_imem.", errors);

        $finish;
    end

endmodule