
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.02.2026 00:48:03
// Design Name: 
// Module Name: tb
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

`timescale 1ns/1ps

module tb_TPU_top;

    // Clock and reset
    reg clk;
    reg rst;

   
    reg w_en ;

    // Matrix A inputs
    reg [31:0] A0,A1,A2,A3,
               A4,A5,A6,A7,
               A8,A9,A10,A11,
               A12,A13,A14,A15;

    // Matrix B inputs
    reg [31:0] B0,B1,B2,B3,
               B4,B5,B6,B7,
               B8,B9,B10,B11,
               B12,B13,B14,B15;

    // Outputs
    wire [63:0] c0,c1,c2,c3,
                c4,c5,c6,c7,
                c8,c9,c10,c11,
                c12,c13,c14,c15;

    wire TPU_done;

    // DUT
    TPU_top dut (
        .A0(A0), .A1(A1), .A2(A2), .A3(A3),
        .A4(A4), .A5(A5), .A6(A6), .A7(A7),
        .A8(A8), .A9(A9), .A10(A10), .A11(A11),
        .A12(A12), .A13(A13), .A14(A14), .A15(A15),

        .B0(B0), .B1(B1), .B2(B2), .B3(B3),
        .B4(B4), .B5(B5), .B6(B6), .B7(B7),
        .B8(B8), .B9(B9), .B10(B10), .B11(B11),
        .B12(B12), .B13(B13), .B14(B14), .B15(B15),

        .w_en(w_en),
        .clk(clk),
        .rst(rst),

        .c0(c0), .c1(c1), .c2(c2), .c3(c3),
        .c4(c4), .c5(c5), .c6(c6), .c7(c7),
        .c8(c8), .c9(c9), .c10(c10), .c11(c11),
        .c12(c12), .c13(c13), .c14(c14), .c15(c15),

        .TPU_done(TPU_done)
    );

    // Clock: 10ns period
    always #5 clk = ~clk;

    initial begin
        // Init
        clk = 0;
        rst = 1;
        w_en = 1'b1;

        // Zero matrices
        A0=2;  A1=1;  A2=2;  A3=2;
        A4=2;  A5=2;  A6=2;  A7=22;
        A8=2;  A9=20;  A10=2; A11=2;
        A12=2; A13=2; A14=2; A15=2;

        B0=2;  B1=2;  B2=2;  B3=2;
        B4=2;  B5=2;  B6=2;  B7=23;
        B8=2;  B9=2;  B10=2; B11=2;
        B12=2; B13=2; B14=2; B15=2;


        // Let it run
        #10;
// Init
        rst = 0;
        w_en = 1'b1;

        // Zero matrices
        A0=2;  A1=2;  A2=3;  A3=2;
        A4=5;  A5=2;  A6=5;  A7=2;
        A8=2;  A9=2;  A10=2; A11=2;
        A12=2; A13=2; A14=2; A15=2;

        B0=2;  B1=1;  B2=2;  B3=2;
        B4=2;  B5=2;  B6=2;  B7=2;
        B8=2;  B9=2;  B10=2; B11=2;
        B12=2; B13=2; B14=2; B15=2;

        // Let it run
        #10;
        
         rst = 0;
        w_en = 1'b0;

        // Zero matrices
        A0=2;  A1=2;  A2=3;  A3=2;
        A4=5;  A5=2;  A6=5;  A7=2;
        A8=2;  A9=2;  A10=7; A11=2;
        A12=2; A13=2; A14=2; A15=2;

        B0=2;  B1=1;  B2=2;  B3=2;
        B4=2000;  B5=2;  B6=2;  B7=10;
        B8=2;  B9=2;  B10=2; B11=2;
        B12=2; B13=2; B14=2; B15=2;

 #500;
        $finish;
    end

endmodule

