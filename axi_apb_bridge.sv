module axi_apb_bridge #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input  logic                     clk,
    input  logic                     rst,

    // AXI4-Lite Write Address
    input  logic [ADDR_WIDTH-1:0]    s_axi_awaddr,
    input  logic                     s_axi_awvalid,
    output logic                     s_axi_awready,

    // AXI4-Lite Write Data
    input  logic [DATA_WIDTH-1:0]    s_axi_wdata,
    input  logic [DATA_WIDTH/8-1:0]  s_axi_wstrb,
    input  logic                     s_axi_wvalid,
    output logic                     s_axi_wready,

    // AXI4-Lite Write Response
    output logic [1:0]               s_axi_bresp,
    output logic                     s_axi_bvalid,
    input  logic                     s_axi_bready,

    // AXI4-Lite Read Address
    input  logic [ADDR_WIDTH-1:0]    s_axi_araddr,
    input  logic                     s_axi_arvalid,
    output logic                     s_axi_arready,

    // AXI4-Lite Read Data
    output logic [DATA_WIDTH-1:0]    s_axi_rdata,
    output logic [1:0]               s_axi_rresp,
    output logic                     s_axi_rvalid,
    input  logic                     s_axi_rready,

    // APB
    output logic [ADDR_WIDTH-1:0]    paddr,
    output logic [DATA_WIDTH-1:0]    pwdata,
    output logic [DATA_WIDTH/8-1:0]  pstrb,
    output logic                     pwrite,
    output logic                     psel,
    output logic                     penable,

    input  logic [DATA_WIDTH-1:0]    prdata,
    input  logic                     pready,
    input  logic                     pslverr
);

    typedef enum logic [2:0] {
        IDLE,
        WRITE_SETUP,
        WRITE_ACCESS,
        WRITE_RESP,
        READ_SETUP,
        READ_ACCESS,
        READ_RESP
    } state_t;

    state_t state;

    logic [ADDR_WIDTH-1:0] awaddr_reg;
    logic [DATA_WIDTH-1:0] wdata_reg;
    logic [DATA_WIDTH/8-1:0] wstrb_reg;
    logic [ADDR_WIDTH-1:0] araddr_reg;

    logic aw_received;
    logic w_received;

    always_comb begin
        s_axi_awready = 1'b0;
        s_axi_wready  = 1'b0;
        s_axi_arready = 1'b0;

        if (state == IDLE) begin
            s_axi_awready = !aw_received;
            s_axi_wready  = !w_received;
            s_axi_arready = !aw_received && !w_received;
        end
    end

    always_comb begin
        paddr   = '0;
        pwdata  = '0;
        pstrb   = '0;
        pwrite  = 1'b0;
        psel    = 1'b0;
        penable = 1'b0;

        case (state)

            WRITE_SETUP: begin
                paddr   = awaddr_reg;
                pwdata  = wdata_reg;
                pstrb   = wstrb_reg;
                pwrite  = 1'b1;
                psel    = 1'b1;
                penable = 1'b0;
            end

            WRITE_ACCESS: begin
                paddr   = awaddr_reg;
                pwdata  = wdata_reg;
                pstrb   = wstrb_reg;
                pwrite  = 1'b1;
                psel    = 1'b1;
                penable = 1'b1;
            end

            READ_SETUP: begin
                paddr   = araddr_reg;
                pwrite  = 1'b0;
                psel    = 1'b1;
                penable = 1'b0;
            end

            READ_ACCESS: begin
                paddr   = araddr_reg;
                pwrite  = 1'b0;
                psel    = 1'b1;
                penable = 1'b1;
            end

            default: begin
            end

        endcase
    end

    always_ff @(posedge clk) begin

        if (rst) begin
            state        <= IDLE;

            awaddr_reg   <= '0;
            wdata_reg    <= '0;
            wstrb_reg    <= '0;
            araddr_reg   <= '0;

            aw_received  <= 1'b0;
            w_received   <= 1'b0;

            s_axi_bresp  <= 2'b00;
            s_axi_bvalid <= 1'b0;

            s_axi_rdata  <= '0;
            s_axi_rresp  <= 2'b00;
            s_axi_rvalid <= 1'b0;
        end

        else begin

            case (state)

                IDLE: begin

                    s_axi_bvalid <= 1'b0;
                    s_axi_rvalid <= 1'b0;

                    if (s_axi_awvalid && s_axi_awready) begin
                        awaddr_reg  <= s_axi_awaddr;
                        aw_received <= 1'b1;
                    end

                    if (s_axi_wvalid && s_axi_wready) begin
                        wdata_reg  <= s_axi_wdata;
                        wstrb_reg  <= s_axi_wstrb;
                        w_received <= 1'b1;
                    end

                    if ((aw_received || (s_axi_awvalid && s_axi_awready)) &&
                        (w_received || (s_axi_wvalid && s_axi_wready))) begin
                        state <= WRITE_SETUP;
                    end

                    else if (s_axi_arvalid && s_axi_arready) begin
                        araddr_reg <= s_axi_araddr;
                        state <= READ_SETUP;
                    end

                end

                WRITE_SETUP: begin
                    state <= WRITE_ACCESS;
                end

                WRITE_ACCESS: begin
                    if (pready) begin
                        if (pslverr)
                            s_axi_bresp <= 2'b10;
                        else
                            s_axi_bresp <= 2'b00;

                        s_axi_bvalid <= 1'b1;
                        state <= WRITE_RESP;
                    end
                end

                WRITE_RESP: begin
                    if (s_axi_bready) begin
                        s_axi_bvalid <= 1'b0;
                        aw_received <= 1'b0;
                        w_received  <= 1'b0;
                        state <= IDLE;
                    end
                end

                READ_SETUP: begin
                    state <= READ_ACCESS;
                end

                READ_ACCESS: begin
                    if (pready) begin
                        s_axi_rdata <= prdata;

                        if (pslverr)
                            s_axi_rresp <= 2'b10;
                        else
                            s_axi_rresp <= 2'b00;

                        s_axi_rvalid <= 1'b1;
                        state <= READ_RESP;
                    end
                end

                READ_RESP: begin
                    if (s_axi_rready) begin
                        s_axi_rvalid <= 1'b0;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    aw_received <= 1'b0;
                    w_received  <= 1'b0;
                end

            endcase
        end
    end

endmodule