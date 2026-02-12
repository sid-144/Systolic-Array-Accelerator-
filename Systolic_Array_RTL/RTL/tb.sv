`timescale 1ns / 1ps

module tb_TPU_top;

    // Clock & reset
    reg clk;
    reg rst;

    // Inputs
    reg w_en;
    reg [31:0]
        A0,A1,A2,A3,
        A4,A5,A6,A7,
        A8,A9,A10,A11,
        A12,A13,A14,A15;

    reg [31:0]
        B0,B1,B2,B3,
        B4,B5,B6,B7,
        B8,B9,B10,B11,
        B12,B13,B14,B15;

    // Outputs
    wire [63:0]
        c0,c1,c2,c3,
        c4,c5,c6,c7,
        c8,c9,c10,c11,
        c12,c13,c14,c15;

    wire TPU_done;
    wire array_start;

    // DUT instantiation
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

        .TPU_done(TPU_done),
        .array_start(array_start)
    );

    // Clock generation (100 MHz)
    always #5 clk = ~clk;

    integer outfile;

    initial begin
        // Init
        clk = 0;
        rst = 1;
        w_en = 0;

        // Reset
        #20 rst = 0;

        A0=2;  A1=3;  A2=1;  A3=4;
A4=5;  A5=2;  A6=3;  A7=1;
A8=4;  A9=5;  A10=2; A11=3;
A12=1; A13=4; A14=5; A15=2;


       B0=3;  B1=1;  B2=2;  B3=4;
B4=2;  B5=3;  B6=1;  B7=5;
B8=4;  B9=2;  B10=3; B11=1;
B12=1; B13=5; B14=4; B15=2;

        // Load matrices
        #10 w_en = 1;
        #10 w_en = 0;

        // Wait for TPU completion
        wait (TPU_done == 1);

        // Open output file
        outfile = $fopen("tpu_matrix_output.txt", "w");
        $fdisplay(outfile, "====================================");
$fdisplay(outfile, "Matrix A");
$fdisplay(outfile, "------------------------------------");
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", A0,  A1,  A2,  A3);
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", A4,  A5,  A6,  A7);
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", A8,  A9,  A10, A11);
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", A12, A13, A14, A15);
$fdisplay(outfile, "");

$fdisplay(outfile, "Matrix B");
$fdisplay(outfile, "------------------------------------");
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", B0,  B1,  B2,  B3);
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", B4,  B5,  B6,  B7);
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", B8,  B9,  B10, B11);
$fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", B12, B13, B14, B15);
$fdisplay(outfile, "");


        $fdisplay(outfile, "Output Matrix C = A x B");
        $fdisplay(outfile, "");
        $fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", c0,  c1,  c2,  c3);
        $fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", c4,  c5,  c6,  c7);
        $fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", c8,  c9,  c10, c11);
        $fdisplay(outfile, "[ %0d  %0d  %0d  %0d ]", c12, c13, c14, c15);

        $fclose(outfile);

        $display("Matrix multiplication complete. Results written to tpu_matrix_output.txt");
        $finish;
    end

endmodule
