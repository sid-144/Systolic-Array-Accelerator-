`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.02.2026 11:01:41
// Design Name: 
// Module Name: Dual_port_sram
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


////////////////ctrl unit
//////////sram memory

module true_dual_port_sram #(
    parameter DATA_WIDTH = 512,
    parameter ADDR_WIDTH = 10,
    parameter DEPTH      = 1024
)(
    input  logic clk,

    // -------- Port A --------
    input  logic                  we_a,
    input  logic                  rd_a,
    input  logic [ADDR_WIDTH-1:0] addr_a,
    input  logic [DATA_WIDTH-1:0] wdata_a,
    output logic [DATA_WIDTH-1:0] rdata_a,

    // -------- Port B --------
    input  logic                  we_b,
    input  logic                  rd_b,
    input  logic [ADDR_WIDTH-1:0] addr_b,
    input  logic [DATA_WIDTH-1:0] wdata_b,
    output logic [DATA_WIDTH-1:0] rdata_b
);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always_ff @(posedge clk) begin
        // --------------------
        // PORT A WRITE
        // --------------------
        if (we_a) begin
            mem[addr_a] <= wdata_a;
        end

        // --------------------
        // PORT B WRITE
        // --------------------
        if (we_b) begin
            mem[addr_b] <= wdata_b;
        end

        // --------------------
        // PORT A READ (sync)
        // --------------------
        if (rd_a) begin
            rdata_a <= mem[addr_a];
        end

        // --------------------
        // PORT B READ (sync)
        // --------------------
        if (rd_b) begin
            rdata_b <= mem[addr_b];
        end
    end

endmodule



