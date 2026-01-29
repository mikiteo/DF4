module axi_gpio_out #(
    parameter int ADDR_WIDTH = 8,
    parameter int DATA_WIDTH = 32,
    parameter int N_GPIO     = 4,
    parameter logic [N_GPIO-1:0] RESET_VALUE = '0
) (
    input  logic                      s_axi_aclk,
    input  logic                      s_axi_aresetn,

    // AXI4-Lite
    input  logic [ADDR_WIDTH-1:0]     s_axi_araddr,
    input  logic                      s_axi_arvalid,
    output logic                      s_axi_arready,

    input  logic [ADDR_WIDTH-1:0]     s_axi_awaddr,
    input  logic                      s_axi_awvalid,
    output logic                      s_axi_awready,

    input  logic [DATA_WIDTH-1:0]     s_axi_wdata,
    input  logic [(DATA_WIDTH/8)-1:0] s_axi_wstrb,
    input  logic                      s_axi_wvalid,
    output logic                      s_axi_wready,

    output logic [1:0]                s_axi_bresp,
    output logic                      s_axi_bvalid,
    input  logic                      s_axi_bready,

    output logic [DATA_WIDTH-1:0]     s_axi_rdata,
    output logic [1:0]                s_axi_rresp,
    output logic                      s_axi_rvalid,
    input  logic                      s_axi_rready,

    // GPIO out
    output logic [N_GPIO-1:0]         gpio_out
);

    localparam logic [ADDR_WIDTH-1:0] A_DATA = 'h00;

    logic [N_GPIO-1:0] out_reg;

    always_comb begin
        gpio_out = out_reg;
    end

    logic                  aw_hold, w_hold;
    logic [ADDR_WIDTH-1:0] awaddr_q;
    logic [DATA_WIDTH-1:0] wdata_q;

    wire wr_can_accept = s_axi_aresetn && !s_axi_bvalid;
    assign s_axi_awready = wr_can_accept && !aw_hold;
    assign s_axi_wready  = wr_can_accept && !w_hold;

    always_ff @(posedge s_axi_aclk) begin : p_aw
        if (!s_axi_aresetn) begin
            aw_hold  <= 1'b0;
            awaddr_q <= '0;
        end else begin
            if (s_axi_awready && s_axi_awvalid) begin
                aw_hold  <= 1'b1;
                awaddr_q <= s_axi_awaddr;
            end
            if (aw_hold && w_hold && !s_axi_bvalid)
                aw_hold <= 1'b0;
        end
    end

    always_ff @(posedge s_axi_aclk) begin : p_w
        if (!s_axi_aresetn) begin
            w_hold  <= 1'b0;
            wdata_q <= '0;
        end else begin
            if (s_axi_wready && s_axi_wvalid) begin
                w_hold  <= 1'b1;
                wdata_q <= s_axi_wdata;
            end
            if (aw_hold && w_hold && !s_axi_bvalid)
                w_hold <= 1'b0;
        end
    end

    wire wr_fire = aw_hold && w_hold && !s_axi_bvalid;

    always_ff @(posedge s_axi_aclk) begin : p_write_and_b
        if (!s_axi_aresetn) begin
            out_reg     <= RESET_VALUE;
            s_axi_bvalid <= 1'b0;
            s_axi_bresp  <= 2'b00;
        end else begin
            if (s_axi_bvalid && s_axi_bready)
                s_axi_bvalid <= 1'b0;

            if (wr_fire) begin
                if (awaddr_q == A_DATA)
                    out_reg <= wdata_q[N_GPIO-1:0];

                s_axi_bvalid <= 1'b1;
                s_axi_bresp  <= 2'b00; // OKAY
            end
        end
    end

    logic                  ar_hold;
    logic [ADDR_WIDTH-1:0] araddr_q;

    wire rd_can_accept = s_axi_aresetn && !s_axi_rvalid;
    assign s_axi_arready = rd_can_accept && !ar_hold;

    always_ff @(posedge s_axi_aclk) begin : p_ar
        if (!s_axi_aresetn) begin
            ar_hold  <= 1'b0;
            araddr_q <= '0;
        end else begin
            if (s_axi_arready && s_axi_arvalid) begin
                ar_hold  <= 1'b1;
                araddr_q <= s_axi_araddr;
            end
            if (ar_hold && !s_axi_rvalid)
                ar_hold <= 1'b0;
        end
    end

    wire rd_fire = ar_hold && !s_axi_rvalid;

    always_ff @(posedge s_axi_aclk) begin : p_read
        if (!s_axi_aresetn) begin
            s_axi_rvalid <= 1'b0;
            s_axi_rresp  <= 2'b00;
            s_axi_rdata  <= '0;
        end else begin
            if (s_axi_rvalid && s_axi_rready)
                s_axi_rvalid <= 1'b0;

            if (rd_fire) begin
                logic [DATA_WIDTH-1:0] r;
                r <= '0;

                if (araddr_q == A_DATA)
                    r[N_GPIO-1:0] <= out_reg;

                s_axi_rdata  <= r;
                s_axi_rresp  <= 2'b00;
                s_axi_rvalid <= 1'b1;
            end
        end
    end

endmodule
