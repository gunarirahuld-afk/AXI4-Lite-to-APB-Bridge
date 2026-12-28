`timescale 1ns/1ps

module tb_axi_apb;

    localparam ADDR_WIDTH = 32;
    localparam DATA_WIDTH = 32;

    logic clk;
    logic rst;

    logic [ADDR_WIDTH-1:0]   s_axi_awaddr;
    logic                    s_axi_awvalid;
    logic                    s_axi_awready;

    logic [DATA_WIDTH-1:0]   s_axi_wdata;
    logic [DATA_WIDTH/8-1:0] s_axi_wstrb;
    logic                    s_axi_wvalid;
    logic                    s_axi_wready;

    logic [1:0]              s_axi_bresp;
    logic                    s_axi_bvalid;
    logic                    s_axi_bready;

    logic [ADDR_WIDTH-1:0]   s_axi_araddr;
    logic                    s_axi_arvalid;
    logic                    s_axi_arready;

    logic [DATA_WIDTH-1:0]   s_axi_rdata;
    logic [1:0]              s_axi_rresp;
    logic                    s_axi_rvalid;
    logic                    s_axi_rready;

    logic [ADDR_WIDTH-1:0]   paddr;
    logic [DATA_WIDTH-1:0]   pwdata;
    logic [DATA_WIDTH/8-1:0] pstrb;
    logic                    pwrite;
    logic                    psel;
    logic                    penable;

    logic [DATA_WIDTH-1:0]   prdata;
    logic                    pready;
    logic                    pslverr;

    axi_apb_bridge #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),

        .s_axi_awaddr(s_axi_awaddr),
        .s_axi_awvalid(s_axi_awvalid),
        .s_axi_awready(s_axi_awready),

        .s_axi_wdata(s_axi_wdata),
        .s_axi_wstrb(s_axi_wstrb),
        .s_axi_wvalid(s_axi_wvalid),
        .s_axi_wready(s_axi_wready),

        .s_axi_bresp(s_axi_bresp),
        .s_axi_bvalid(s_axi_bvalid),
        .s_axi_bready(s_axi_bready),

        .s_axi_araddr(s_axi_araddr),
        .s_axi_arvalid(s_axi_arvalid),
        .s_axi_arready(s_axi_arready),

        .s_axi_rdata(s_axi_rdata),
        .s_axi_rresp(s_axi_rresp),
        .s_axi_rvalid(s_axi_rvalid),
        .s_axi_rready(s_axi_rready),

        .paddr(paddr),
        .pwdata(pwdata),
        .pstrb(pstrb),
        .pwrite(pwrite),
        .psel(psel),
        .penable(penable),

        .prdata(prdata),
        .pready(pready),
        .pslverr(pslverr)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("axi_apb.vcd");
        $dumpvars(0, tb_axi_apb);
    end

    initial begin
        #100000;
        $fatal(1, "Timed out waiting for AXI/APB transactions");
    end

    always @(posedge clk) begin
        if (psel && penable)
            pready <= 1'b1;
        else
            pready <= 1'b0;
    end

    always @(posedge clk) begin
        if (psel && penable && !pwrite)
            prdata <= 32'h12345678;
    end

    initial begin

        clk = 1'b0;
        rst = 1'b1;

        s_axi_awaddr  = 32'h0;
        s_axi_awvalid = 1'b0;

        s_axi_wdata   = 32'h0;
        s_axi_wstrb   = 4'b0000;
        s_axi_wvalid  = 1'b0;

        s_axi_bready  = 1'b0;

        s_axi_araddr  = 32'h0;
        s_axi_arvalid = 1'b0;

        s_axi_rready  = 1'b0;

        prdata  = 32'h0;
        pready  = 1'b0;
        pslverr = 1'b0;

        #20;
        rst = 1'b0;

        // =====================================================
        // AXI4-Lite WRITE
        // =====================================================

        @(posedge clk);

        s_axi_awaddr  <= 32'h00001000;
        s_axi_awvalid <= 1'b1;

        s_axi_wdata   <= 32'hDEADBEEF;
        s_axi_wstrb   <= 4'b1111;
        s_axi_wvalid  <= 1'b1;

        @(posedge clk);

        s_axi_awvalid <= 1'b0;
        s_axi_wvalid  <= 1'b0;

        wait (s_axi_bvalid == 1'b1);

        $display("AXI WRITE COMPLETE");
        $display("Write Address = %h", s_axi_awaddr);
        $display("Write Data    = %h", s_axi_wdata);
        $display("Write Response = %b", s_axi_bresp);
        if (s_axi_bresp !== 2'b00)
            $fatal(1, "Write response failed: %b", s_axi_bresp);

        s_axi_bready <= 1'b1;

        @(posedge clk);

        s_axi_bready <= 1'b0;

        // =====================================================
        // AXI4-Lite READ
        // =====================================================

        @(posedge clk);

        s_axi_araddr  <= 32'h00001000;
        s_axi_arvalid <= 1'b1;

        @(posedge clk);

        s_axi_arvalid <= 1'b0;

        wait (s_axi_rvalid == 1'b1);

        $display("AXI READ COMPLETE");
        $display("Read Address  = %h", s_axi_araddr);
        $display("Read Data     = %h", s_axi_rdata);
        $display("Read Response = %b", s_axi_rresp);
        if (s_axi_rresp !== 2'b00)
            $fatal(1, "Read response failed: %b", s_axi_rresp);

        if (s_axi_rdata == 32'h12345678)
            $display("READ TEST: PASS");
        else
            $fatal(1, "Read data mismatch: got %h, expected 12345678", s_axi_rdata);

        s_axi_rready <= 1'b1;

        @(posedge clk);

        s_axi_rready <= 1'b0;

        #20;

        $display("======================================");
        $display("AXI4-Lite to APB Bridge Test Complete");
        $display("======================================");

        $finish;

    end

endmodule