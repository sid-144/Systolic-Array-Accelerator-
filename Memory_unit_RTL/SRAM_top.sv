module sram_buffer #(
    parameter DATA_WIDTH = 512,
    parameter ADDR_WIDTH = 10,
    parameter DEPTH      = 1024,
    parameter BASE_A     = 0,
    parameter BASE_B     = 512
)(
    input  logic clk,
    input  logic rst,

    // -------------------------
    // Write-side inputs
    // -------------------------
    input  logic                   we_a_in,
    input  logic                   we_b_in,
    input  logic [DATA_WIDTH-1:0]  wdata_a,
    input  logic [DATA_WIDTH-1:0]  wdata_b,

    // -------------------------
    // Read control
    // -------------------------
    input  logic mapper_ready,

    // -------------------------
    // Read data outputs
    // -------------------------
    output logic [DATA_WIDTH-1:0] rdata_a,
    output logic [DATA_WIDTH-1:0] rdata_b,
    output logic w_en
);

    // ============================================================
    // Internal wires
    // ============================================================
    logic                   we_a, we_b;
    logic                   rd_a, rd_b;
    logic [ADDR_WIDTH-1:0]  addr_a, addr_b;

    // ============================================================
    // SRAM Controller
    // ============================================================
    tpu_sram_control #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .BASE_A(BASE_A),
        .BASE_B(BASE_B)
    ) u_ctrl (
        .clk(clk),
        .rst(rst),

        .we_a_in(we_a_in),
        .we_b_in(we_b_in),
        .mapper_ready(mapper_ready),

        .we_a(we_a),
        .rd_a(rd_a),
        .addr_a(addr_a),

        .we_b(we_b),
        .rd_b(rd_b),
        .addr_b(addr_b),
        .w_en(w_en)
    );

    // ============================================================
    // True Dual-Port SRAM
    // ============================================================
    true_dual_port_sram #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH)
    ) u_sram (
        .clk(clk),

        // Port A
        .we_a(we_a),
        .rd_a(rd_a),
        .addr_a(addr_a),
        .wdata_a(wdata_a),
        .rdata_a(rdata_a),

        // Port B
        .we_b(we_b),
        .rd_b(rd_b),
        .addr_b(addr_b),
        .wdata_b(wdata_b),
        .rdata_b(rdata_b)
    );

endmodule