`timescale 1ns / 1ps
module block (
    input  logic [31:0] data_in_vert,
    input  logic [31:0] data_in_horz,
    input  logic        clk_i,
    input  logic        rst_i,
    input  logic        valid,

    output logic [31:0] data_out_vert,
    output logic [31:0] data_out_horz,
    output logic [63:0] accum_out
);

    logic [63:0] mul_result;

    assign mul_result = valid ? (data_in_vert * data_in_horz) : 64'd0;

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            accum_out     <= 64'd0;
            data_out_horz <= 32'd0;
            data_out_vert <= 32'd0;
        end
        else begin
            data_out_horz <= data_in_horz;
            data_out_vert <= data_in_vert;
            accum_out     <= accum_out + mul_result;
        end
    end

endmodule

module systolic_array (
    data_in_horz0, data_in_horz4, data_in_horz8, data_in_horz12,
    data_in_vert0, data_in_vert1, data_in_vert2, data_in_vert3,PE_valid,
    clk_i, rst_i, done,accum_out0,  accum_out1,  accum_out2,  accum_out3,
    accum_out4,  accum_out5,  accum_out6,  accum_out7, accum_out8,  accum_out9,  accum_out10, accum_out11,
    accum_out12, accum_out13, accum_out14, accum_out15
);

    input  [31:0] data_in_horz0, data_in_horz4, data_in_horz8, data_in_horz12;
    input  [31:0] data_in_vert0, data_in_vert1, data_in_vert2, data_in_vert3;
    input         clk_i, rst_i;
    input [15:0] PE_valid;
    output reg done;
    output [63:0] accum_out0,  accum_out1,  accum_out2,  accum_out3;
    output [63:0] accum_out4,  accum_out5,  accum_out6,  accum_out7;
    output [63:0] accum_out8,  accum_out9,  accum_out10, accum_out11;
    output [63:0] accum_out12, accum_out13, accum_out14, accum_out15;

    reg [3:0] count;

    wire [31:0] data_out_vert0,  data_out_vert1,  data_out_vert2,  data_out_vert3;
    wire [31:0] data_out_vert4,  data_out_vert5,  data_out_vert6,  data_out_vert7;
    wire [31:0] data_out_vert8,  data_out_vert9,  data_out_vert10, data_out_vert11;
    wire [31:0] data_out_vert12, data_out_vert13, data_out_vert14, data_out_vert15;

    wire [31:0] data_out_horz0,  data_out_horz1,  data_out_horz2,  data_out_horz3;
    wire [31:0] data_out_horz4,  data_out_horz5,  data_out_horz6,  data_out_horz7;
    wire [31:0] data_out_horz8,  data_out_horz9,  data_out_horz10, data_out_horz11;
    wire [31:0] data_out_horz12, data_out_horz13, data_out_horz14, data_out_horz15;

    // First row
    block P0  (data_in_vert0, data_in_horz0, clk_i, rst_i, PE_valid[0], data_out_vert0, data_out_horz0, accum_out0);
    block P1  (data_in_vert1, data_out_horz0, clk_i, rst_i, PE_valid[1], data_out_vert1, data_out_horz1, accum_out1);
    block P2  (data_in_vert2, data_out_horz1, clk_i, rst_i,PE_valid[2],  data_out_vert2, data_out_horz2, accum_out2);
    block P3  (data_in_vert3, data_out_horz2, clk_i, rst_i,PE_valid[3], data_out_vert3, data_out_horz3, accum_out3);

    // First column
    block P4  (data_out_vert0, data_in_horz4, clk_i, rst_i,PE_valid[4], data_out_vert4, data_out_horz4, accum_out4);
    block P8  (data_out_vert4, data_in_horz8, clk_i, rst_i,PE_valid[8], data_out_vert8, data_out_horz8, accum_out8);
    block P12 (data_out_vert8, data_in_horz12, clk_i, rst_i,PE_valid[12], data_out_vert12, data_out_horz12, accum_out12);

    // Second row
    block P5  (data_out_vert1, data_out_horz4, clk_i, rst_i,PE_valid[5], data_out_vert5, data_out_horz5, accum_out5);
    block P6  (data_out_vert2, data_out_horz5, clk_i, rst_i,PE_valid[6], data_out_vert6, data_out_horz6, accum_out6);
    block P7  (data_out_vert3, data_out_horz6, clk_i, rst_i,PE_valid[7], data_out_vert7, data_out_horz7, accum_out7);

    // Third row
    block P9  (data_out_vert5, data_out_horz8,  clk_i, rst_i,PE_valid[9], data_out_vert9,  data_out_horz9,  accum_out9);
    block P10 (data_out_vert6, data_out_horz9,  clk_i, rst_i,PE_valid[10], data_out_vert10, data_out_horz10, accum_out10);
    block P11 (data_out_vert7, data_out_horz10, clk_i, rst_i,PE_valid[11], data_out_vert11, data_out_horz11, accum_out11);

    // Fourth row
    block P13 (data_out_vert9,  data_out_horz12, clk_i, rst_i,PE_valid[13], data_out_vert13, data_out_horz13, accum_out13);
    block P14 (data_out_vert10, data_out_horz13, clk_i, rst_i,PE_valid[14], data_out_vert14, data_out_horz14, accum_out14);
    block P15 (data_out_vert11, data_out_horz14, clk_i, rst_i,PE_valid[15], data_out_vert15, data_out_horz15, accum_out15);

    // Done logic
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            done  <= 1'b0;
            count <= 4'd0;
        end
        else begin
            if (count == 4'd10) begin
                done  <= 1'b1;
                count <= 4'd0;
            end
            else begin
                done  <= 1'b0;
                count <= count + 1'b1;
            end
        end
    end

endmodule

