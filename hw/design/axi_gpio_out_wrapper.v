module axi_gpio_out_wrapper #(
    parameter ADDR_WIDTH   = 8,
    parameter DATA_WIDTH   = 32,
    parameter N_GPIO       = 4,
    parameter RESET_VALUE  = {N_GPIO{1'b0}}
) (
    input                       s_axi_aclk,
    input                       s_axi_aresetn,

    // AXI4-Lite
    input      [ADDR_WIDTH-1:0] s_axi_araddr,
    input                       s_axi_arvalid,
    output                      s_axi_arready,

    input      [ADDR_WIDTH-1:0] s_axi_awaddr,
    input                       s_axi_awvalid,
    output                      s_axi_awready,

    input      [DATA_WIDTH-1:0] s_axi_wdata,
    input      [(DATA_WIDTH/8)-1:0] s_axi_wstrb,
    input                       s_axi_wvalid,
    output                      s_axi_wready,

    output     [1:0]            s_axi_bresp,
    output                      s_axi_bvalid,
    input                       s_axi_bready,

    output     [DATA_WIDTH-1:0] s_axi_rdata,
    output     [1:0]            s_axi_rresp,
    output                      s_axi_rvalid,
    input                       s_axi_rready,

    // GPIO out
    output     [N_GPIO-1:0]     gpio_out
);

    axi_gpio_out #(
        .ADDR_WIDTH   (ADDR_WIDTH),
        .DATA_WIDTH   (DATA_WIDTH),
        .N_GPIO       (N_GPIO),
        .RESET_VALUE  (RESET_VALUE)
    ) u_axi_gpio_out (
        .s_axi_aclk    (s_axi_aclk),
        .s_axi_aresetn (s_axi_aresetn),

        .s_axi_araddr  (s_axi_araddr),
        .s_axi_arvalid (s_axi_arvalid),
        .s_axi_arready (s_axi_arready),

        .s_axi_awaddr  (s_axi_awaddr),
        .s_axi_awvalid (s_axi_awvalid),
        .s_axi_awready (s_axi_awready),

        .s_axi_wdata   (s_axi_wdata),
        .s_axi_wstrb   (s_axi_wstrb),
        .s_axi_wvalid  (s_axi_wvalid),
        .s_axi_wready  (s_axi_wready),

        .s_axi_bresp   (s_axi_bresp),
        .s_axi_bvalid  (s_axi_bvalid),
        .s_axi_bready  (s_axi_bready),

        .s_axi_rdata   (s_axi_rdata),
        .s_axi_rresp   (s_axi_rresp),
        .s_axi_rvalid  (s_axi_rvalid),
        .s_axi_rready  (s_axi_rready),

        .gpio_out      (gpio_out)
    );

endmodule
