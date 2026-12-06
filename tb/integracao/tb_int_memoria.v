`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"

module tb_int_memoria;

    reg         clk;
    reg  [31:0] addr;
    reg  [31:0] store_data;
    reg  [2:0]  funct3;
    reg         mem_read;
    reg         mem_write;

    wire [31:0] dmem_rdata;
    wire        dmem_we;
    wire [3:0]  dmem_be;
    wire [31:0] dmem_wdata;
    wire [31:0] load_data;
    wire        fault;

    integer erros;
    integer idx;

    // Instanciação integrada: LSU <-> DMEM
    lsu u_lsu (
        .addr(addr),
        .store_data(store_data),
        .funct3(funct3),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .dmem_rdata(dmem_rdata),
        .dmem_we(dmem_we),
        .dmem_be(dmem_be),
        .dmem_wdata(dmem_wdata),
        .load_data(load_data),
        .fault(fault)
    );

    dmem u_dmem (
        .clk(clk),
        .we(dmem_we),
        .be(dmem_be),
        .addr(addr),
        .wdata(dmem_wdata),
        .rdata(dmem_rdata)
    );

    // Relógio de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task escrever_mem;
        input [31:0]     end_byte;
        input [31:0]     dado;
        input [2:0]      f3;
        input            fault_esp;
        input [8*32-1:0] rotulo;
        begin
            @(negedge clk);
            addr       = end_byte;
            store_data = dado;
            funct3     = f3;
            mem_read   = 1'b0;
            mem_write  = 1'b1;
            #1;
            if (fault !== fault_esp) begin
                $display("FALHOU [%0s] (store fault): %b (esperado: %b)", rotulo, fault, fault_esp);
                erros = erros + 1;
            end
            @(posedge clk);
            #1;
            mem_write = 1'b0;
        end
    endtask

    task ler_mem;
        input [31:0]     end_byte;
        input [2:0]      f3;
        input [31:0]     dado_esp;
        input            fault_esp;
        input [8*32-1:0] rotulo;
        begin
            @(negedge clk);
            addr       = end_byte;
            store_data = 32'd0;
            funct3     = f3;
            mem_read   = 1'b1;
            mem_write  = 1'b0;
            #1;
            if (fault !== fault_esp) begin
                $display("FALHOU [%0s] (load fault): %b (esperado: %b)", rotulo, fault, fault_esp);
                erros = erros + 1;
            end
            if (!fault_esp && (load_data !== dado_esp)) begin
                $display("FALHOU [%0s]: load_data = 0x%08h (esperado: 0x%08h)", rotulo, load_data, dado_esp);
                erros = erros + 1;
            end
        end
    endtask

    initial begin
        erros      = 0;
        addr       = `DATA_BASE;
        store_data = 32'd0;
        funct3     = 3'b010;
        mem_read   = 1'b0;
        mem_write  = 1'b0;

        for (idx = 0; idx < 2048; idx = idx + 1) begin
            u_dmem.mem[idx] = 32'd0;
        end

        // 1. Store e Load de Word alinhada (SW / LW) em DATA_BASE
        escrever_mem(`DATA_BASE, 32'h89AB_CDEF, 3'b010, 1'b0, "sw_lw_base");
        ler_mem(`DATA_BASE, 3'b010, 32'h89AB_CDEF, 1'b0, "lw_base");

        // 2. Store e Load de Halfword alinhado (SH / LH / LHU) no offset +2
        escrever_mem(`DATA_BASE + 32'h2, 32'h0000_80A5, 3'b001, 1'b0, "sh_off2");
        ler_mem(`DATA_BASE + 32'h2, 3'b001, 32'hFFFF_80A5, 1'b0, "lh_off2");
        ler_mem(`DATA_BASE + 32'h2, 3'b101, 32'h0000_80A5, 1'b0, "lhu_off2");

        // 3. Store e Load de Byte (SB / LB / LBU) no offset +1 (byte negativo 0x9A)
        escrever_mem(`DATA_BASE + 32'h1, 32'h0000_009A, 3'b000, 1'b0, "sb_off1");
        ler_mem(`DATA_BASE + 32'h1, 3'b000, 32'hFFFF_FF9A, 1'b0, "lb_off1");
        ler_mem(`DATA_BASE + 32'h1, 3'b100, 32'h0000_009A, 1'b0, "lbu_off1");

        // 4. Desalinhamento em SW (addr[1:0] != 0) e SH (addr[0] != 0) -> fault = 1
        escrever_mem(`DATA_BASE + 32'h1, 32'hDEAD_BEEF, 3'b010, 1'b1, "sw_misaligned");
        escrever_mem(`DATA_BASE + 32'h1, 32'h0000_1234, 3'b001, 1'b1, "sh_misaligned");

        // 5. Endereço fora da faixa de dados (> DATA_END) -> fault = 1
        ler_mem(`DATA_END + 32'h4, 3'b010, 32'd0, 1'b1, "out_of_range");

        @(negedge clk);
        mem_read  = 1'b0;
        mem_write = 1'b0;
        #1;

        if (erros == 0)
            $display("TESTE OK");
        else
            $display("FALHOU com %0d erro(s).", erros);

        $finish;
    end

endmodule
`default_nettype wire