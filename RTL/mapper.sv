`timescale 1ns / 1ps

module matrix_to_fifo_mapper (
    input  logic        clk,
    input  logic        rst,
    input  logic        load_en,
    input  logic [7:0]       fifo_empty, 

    // Matrix A (Input is row-major: A0-A3 is Row 0)
    input  logic [31:0] A0,  A1,  A2,  A3,
    input  logic [31:0] A4,  A5,  A6,  A7,
    input  logic [31:0] A8,  A9,  A10, A11,
    input  logic [31:0] A12, A13, A14, A15,

    // Matrix B (Input is row-major: B0, B4, B8, B12 is Col 0)
    input  logic [31:0] B0,  B1,  B2,  B3,
    input  logic [31:0] B4,  B5,  B6,  B7,
    input  logic [31:0] B8,  B9,  B10, B11,
    input  logic [31:0] B12, B13, B14, B15,

    // FIFO outputs
    output logic [31:0] fifo_din [0:7],
    output logic [7:0]  fifo_wr_en,
    output logic        done
);

    reg [2:0] state;

    // --- Control Logic ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 3'd0;
            done  <= 1'b0;
        end else begin
            case (state)
                3'd0: begin
                    done <= 1'b0;
                    if (load_en == 1 && fifo_empty == 8'hFF)
                        state <= 3'd1;
                end
                3'd1, 3'd2, 3'd3: begin
                    state <= state + 1'b1;
                end
                3'd4: begin
                    done  <= 1'b1; // Trigger done signal
                    state <= 3'd0;
                end
                default: state <= 3'd0;
            endcase
        end
    end

    // --- Data Mapping Logic (A x B) ---
    // Top FIFOs (0-3) = Columns of B
    // Left FIFOs (4-7) = Rows of A
    always @(*) begin
        // Default values
        fifo_wr_en = (state > 0 && state <= 4) ? 8'hFF : 8'h00;
        
        case (state)
            3'd1: begin
                // Time 1: First element of each Row/Col
                fifo_din[0] = B0;  fifo_din[1] = B1;  fifo_din[2] = B2;  fifo_din[3] = B3;  // Top
                fifo_din[4] = A0;  fifo_din[5] = A4;  fifo_din[6] = A8;  fifo_din[7] = A12; // Left
            end
            3'd2: begin
                // Time 2: Second element
                fifo_din[0] = B4;  fifo_din[1] = B5;  fifo_din[2] = B6;  fifo_din[3] = B7;  // Top
                fifo_din[4] = A1;  fifo_din[5] = A5;  fifo_din[6] = A9;  fifo_din[7] = A13; // Left
            end
            3'd3: begin
                fifo_din[0] = B8;  fifo_din[1] = B9;  fifo_din[2] = B10; fifo_din[3] = B11; // Top
                fifo_din[4] = A2;  fifo_din[5] = A6;  fifo_din[6] = A10; fifo_din[7] = A14; // Left
            end
            3'd4: begin
                fifo_din[0] = B12; fifo_din[1] = B13; fifo_din[2] = B14; fifo_din[3] = B15; // Top
                fifo_din[4] = A3;  fifo_din[5] = A7;  fifo_din[6] = A11; fifo_din[7] = A15; // Left
            end
            default: begin
                fifo_din[0] = 32'b0; fifo_din[1] = 32'b0; fifo_din[2] = 32'b0; fifo_din[3] = 32'b0;
                fifo_din[4] = 32'b0; fifo_din[5] = 32'b0; fifo_din[6] = 32'b0; fifo_din[7] = 32'b0;
            end
        endcase
    end

endmodule