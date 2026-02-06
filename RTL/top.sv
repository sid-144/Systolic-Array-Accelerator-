`timescale 1ns / 1ps


module TPU_top (
input[31:0] A0,A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13, A14, A15,
input[31:0] B0,B1, B2, B3, B4, B5, B6, B7, B8, B9, B10, B11, B12, B13, B14, B15,
input w_en,
input clk,
input rst,
output[63:0] c0,c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15,
output TPU_done,
output array_start
    );
wire tdone;
wire [7:0] e;
reg[7:0] qen ;
reg[7:0] fifo_en;
reg [31:0] map_out [0:7];
reg tpu_start;
reg [31:0] w0,w1,w2,w3,w4,w5,w6,w7;
reg [15:0] pv;
//mapping system
matrix_to_fifo_mapper m1( .clk(clk), .rst(rst), .load_en(w_en),
 .A0(A0),  .A1(A1),  .A2(A2),  .A3(A3),
 .A4(A4),  .A5(A5),  .A6(A6),  .A7(A7),
 .A8(A8),  .A9(A9),  .A10(A10), .A11(A11),
 .A12(A12), .A13(A13), .A14(A14), .A15(A15),

 
 .B0(B0),  .B1(B1),  .B2(B2),  .B3(B3),
 .B4(B4),  .B5(B5),  .B6(B6),  .B7(B7),
 .B8(B8),  .B9(B9),  .B10(B10),.B11(B11),
 .B12(B12),.B13(B13),.B14(B14),.B15(B15),
     
    // FIFO outputs
     .fifo_empty(e),
     .fifo_wr_en(fifo_en),
     .fifo_din(map_out) ,
.done(tpu_start) ) ;   
//Queue system
sync_fifo q0 (.rst(rst),.clk(clk),.wr_en(fifo_en[0]),.rd_en(qen[0]),.din(map_out[0]),.dout(w0),.empty(e[0]),.full());
sync_fifo q1 (.rst(rst),.clk(clk),.wr_en(fifo_en[1]),.rd_en(qen[1]),.din(map_out[1]),.dout(w1),.empty(e[1]),.full());
sync_fifo q2 (.rst(rst),.clk(clk),.wr_en(fifo_en[2]),.rd_en(qen[2]),.din(map_out[2]),.dout(w2),.empty(e[2]),.full());
sync_fifo q3 (.rst(rst),.clk(clk),.wr_en(fifo_en[3]),.rd_en(qen[3]),.din(map_out[3]),.dout(w3),.empty(e[3]),.full());
sync_fifo q4 (.rst(rst),.clk(clk),.wr_en(fifo_en[4]),.rd_en(qen[4]),.din(map_out[4]),.dout(w4),.empty(e[4]),.full());
sync_fifo q5 (.rst(rst),.clk(clk),.wr_en(fifo_en[5]),.rd_en(qen[5]),.din(map_out[5]),.dout(w5),.empty(e[5]),.full());
sync_fifo q6 (.rst(rst),.clk(clk),.wr_en(fifo_en[6]),.rd_en(qen[6]),.din(map_out[6]),.dout(w6),.empty(e[6]),.full());
sync_fifo q7 (.rst(rst),.clk(clk),.wr_en(fifo_en[7]),.rd_en(qen[7]),.din(map_out[7]),.dout(w7),.empty(e[7]),.full()); 	

//systolic array instantiation
systolic_array  s1 (w4,w5,w6,w7,w0,w1,w2,w3,pv,clk,rst,done,c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,c10,c11,c12,c13,c14,c15);

//control unit instantiation
systolic_control_unit  u1 ( .clk(clk),.Sys_start(tpu_start), .PE_valid(pv),.Q_en(qen), .array_done(TPU_done));
assign array_start = tpu_start;


    
    
endmodule
