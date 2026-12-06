`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_lsu;

    reg  [31:0] addr;
    reg  [31:0] store_data;
    reg  [2:0]  funct3;
    reg         mem_read;
    reg         mem_write;
    reg  [31:0] dmem_rdata;

    wire        dmem_we;
    wire [3:0]  dmem_be;
    wire [31:0] dmem_wdata;
    wire [31:0] load_data;
    wire        fault;

    integer erros  = 0;
    integer testes = 0;

    lsu dut (
        .addr       (addr),
        .store_data (store_data),
        .funct3     (funct3),
        .mem_read   (mem_read),
        .mem_write  (mem_write),
        .dmem_rdata (dmem_rdata),
        .dmem_we    (dmem_we),
        .dmem_be    (dmem_be),
        .dmem_wdata (dmem_wdata),
        .load_data  (load_data),
        .fault      (fault)
    );

    task verifica_store (
        input        exp_we,
        input [3:0]  exp_be,
        input [31:0] exp_wdata,
        input        exp_fault,
        input [8*32-1:0] nome
    );
        begin
            #1;
            testes = testes + 1;
            if ((dmem_we !== exp_we) || (dmem_be !== exp_be) ||
                (dmem_wdata !== exp_wdata) || (fault !== exp_fault)) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h f3=%b -> we=%b(exp %b) be=%b(exp %b) wdata=%h(exp %h) fault=%b(exp %b)",
                         nome, addr, funct3, dmem_we, exp_we, dmem_be, exp_be, dmem_wdata, exp_wdata, fault, exp_fault);
            end
        end
    endtask

    task verifica_load (
        input [31:0] exp_ldata,
        input        exp_fault,
        input [8*32-1:0] nome
    );
        begin
            #1;
            testes = testes + 1;
            if ((fault !== exp_fault) || (dmem_we !== 1'b0) ||
                (!exp_fault && (load_data !== exp_ldata))) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h f3=%b rdata=%h -> ldata=%h(exp %h) fault=%b(exp %b) we=%b",
                         nome, addr, funct3, dmem_rdata, load_data, exp_ldata, fault, exp_fault, dmem_we);
            end
        end
    endtask

    initial begin
        $dumpfile("build/tb_lsu.vcd");
        $dumpvars(0, tb_lsu);

        // Valores iniciais seguros
        addr       = `DATA_BASE;
        store_data = 32'd0;
        funct3     = 3'b010;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        dmem_rdata = 32'd0;

        // --------------------------------------------------------------------
        // 1. Operação inativa (mem_read=0, mem_write=0) mesmo com addr inválido
        // --------------------------------------------------------------------
        addr = 32'h00000001;
        verifica_store(1'b0, 4'b0000, 32'd0, 1'b0, "inativo sem fault");

        // --------------------------------------------------------------------
        // 2. STORES: SB (000) com byte replicado {4{rs2[7:0]}} nos 4 offsets
        // --------------------------------------------------------------------
        mem_read   = 1'b0;
        mem_write  = 1'b1;
        funct3     = 3'b000;
        store_data = 32'h123456AB;

        addr = `DATA_BASE + 32'd0; verifica_store(1'b1, 4'b0001, 32'hABABABAB, 1'b0, "sb offset 0");
        addr = `DATA_BASE + 32'd1; verifica_store(1'b1, 4'b0010, 32'hABABABAB, 1'b0, "sb offset 1");
        addr = `DATA_BASE + 32'd2; verifica_store(1'b1, 4'b0100, 32'hABABABAB, 1'b0, "sb offset 2");
        addr = `DATA_BASE + 32'd3; verifica_store(1'b1, 4'b1000, 32'hABABABAB, 1'b0, "sb offset 3");

        // --------------------------------------------------------------------
        // 3. STORES: SH (001) com meia-palavra replicada {2{rs2[15:0]}}
        // --------------------------------------------------------------------
        funct3     = 3'b001;
        store_data = 32'h8765BEEF;

        addr = `DATA_BASE + 32'd0; verifica_store(1'b1, 4'b0011, 32'hBEEFBEEF, 1'b0, "sh offset 0");
        addr = `DATA_BASE + 32'd2; verifica_store(1'b1, 4'b1100, 32'hBEEFBEEF, 1'b0, "sh offset 2");

        // --------------------------------------------------------------------
        // 4. STORES: SW (010)
        // --------------------------------------------------------------------
        funct3     = 3'b010;
        store_data = 32'hCAFEBABE;

        addr = `DATA_BASE;         verifica_store(1'b1, 4'b1111, 32'hCAFEBABE, 1'b0, "sw base");
        addr = `DATA_END - 32'd3;  verifica_store(1'b1, 4'b1111, 32'hCAFEBABE, 1'b0, "sw topo valido");

        // --------------------------------------------------------------------
        // 5. LOADS: LB (000) e LBU (100) nos 4 offsets (sinal vs zero)
        // --------------------------------------------------------------------
        mem_write  = 1'b0;
        mem_read   = 1'b1;
        dmem_rdata = 32'h80FF7F01; // byte3=0x80(-128), byte2=0xFF(-1), byte1=0x7F(+127), byte0=0x01(+1)

        funct3 = 3'b000; // LB (extensão de sinal)
        addr = `DATA_BASE + 32'd0; verifica_load(32'h00000001, 1'b0, "lb offset 0 (+1)");
        addr = `DATA_BASE + 32'd1; verifica_load(32'h0000007F, 1'b0, "lb offset 1 (+127)");
        addr = `DATA_BASE + 32'd2; verifica_load(32'hFFFFFFFF, 1'b0, "lb offset 2 (-1)");
        addr = `DATA_BASE + 32'd3; verifica_load(32'hFFFFFF80, 1'b0, "lb offset 3 (-128)");

        funct3 = 3'b100; // LBU (extensão com zeros)
        addr = `DATA_BASE + 32'd0; verifica_load(32'h00000001, 1'b0, "lbu offset 0");
        addr = `DATA_BASE + 32'd1; verifica_load(32'h0000007F, 1'b0, "lbu offset 1");
        addr = `DATA_BASE + 32'd2; verifica_load(32'h000000FF, 1'b0, "lbu offset 2");
        addr = `DATA_BASE + 32'd3; verifica_load(32'h00000080, 1'b0, "lbu offset 3");

        // --------------------------------------------------------------------
        // 6. LOADS: LH (001), LHU (101) e LW (010)
        // --------------------------------------------------------------------
        dmem_rdata = 32'h80017FFE; // upper=0x8001 (negativo), lower=0x7FFE (positivo)

        funct3 = 3'b001; // LH
        addr = `DATA_BASE + 32'd0; verifica_load(32'h00007FFE, 1'b0, "lh offset 0 (pos)");
        addr = `DATA_BASE + 32'd2; verifica_load(32'hFFFF8001, 1'b0, "lh offset 2 (neg)");

        funct3 = 3'b101; // LHU
        addr = `DATA_BASE + 32'd0; verifica_load(32'h00007FFE, 1'b0, "lhu offset 0");
        addr = `DATA_BASE + 32'd2; verifica_load(32'h00008001, 1'b0, "lhu offset 2");

        funct3 = 3'b010; // LW
        addr = `DATA_BASE + 32'd0; verifica_load(32'h80017FFE, 1'b0, "lw palavra");

        // --------------------------------------------------------------------
        // 7. FAULTS: desalinhamento e fora de faixa (0x2000..0x3FFF)
        // --------------------------------------------------------------------
        mem_read   = 1'b0;
        mem_write  = 1'b1;
        store_data = 32'hDEADBEEF;

        // Desalinhamento em Store (dmem_we deve ser 0)
        funct3 = 3'b001; addr = `DATA_BASE + 32'd1;
        verifica_store(1'b0, 4'b0000, 32'd0, 1'b1, "fault sh desalinhado 1");

        funct3 = 3'b010; addr = `DATA_BASE + 32'd2;
        verifica_store(1'b0, 4'b0000, 32'd0, 1'b1, "fault sw desalinhado 2");

        // Fora de faixa em Store (abaixo de DATA_BASE e acima de DATA_END)
        funct3 = 3'b010; addr = `DATA_BASE - 32'd4;
        verifica_store(1'b0, 4'b0000, 32'd0, 1'b1, "fault sw abaixo DATA_BASE");

        funct3 = 3'b000; addr = `DATA_END + 32'd1;
        verifica_store(1'b0, 4'b0000, 32'd0, 1'b1, "fault sb acima DATA_END");

        // Desalinhamento e fora de faixa em Load
        mem_write = 1'b0;
        mem_read  = 1'b1;

        funct3 = 3'b001; addr = `DATA_BASE + 32'd3;
        verifica_load(32'd0, 1'b1, "fault lh desalinhado 3");

        funct3 = 3'b010; addr = `DATA_BASE + 32'd1;
        verifica_load(32'd0, 1'b1, "fault lw desalinhado 1");

        funct3 = 3'b000; addr = 32'h00001000;
        verifica_load(32'd0, 1'b1, "fault lb em .text");

        funct3 = 3'b010; addr = 32'h00004000;
        verifica_load(32'd0, 1'b1, "fault lw em 0x4000");

        if (erros == 0)
            $display("TESTE OK: tb_lsu (%0d verificacoes)", testes);
        else
            $display("FALHOU: tb_lsu (%0d de %0d)", erros, testes);

        $finish;
    end

endmodule
`default_nettype wire