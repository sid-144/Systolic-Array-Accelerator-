`timescale 1ns / 1ps

module systolic_control_unit (
    input  logic        clk,
    input  logic        Sys_start,

    output logic [15:0] PE_valid,
    output logic [7:0]  Q_en,
    output logic array_done 
);

    // ------------------------------------------------------------
    // State encoding
    // ------------------------------------------------------------
    typedef enum logic [3:0] {
        S_IDLE  = 4'd0,
        S_READY = 4'd1,
        S_1     = 4'd2,
        S_2     = 4'd3,
        S_3     = 4'd4,
        S_4     = 4'd5,
        S_5     = 4'd6,
        S_6     = 4'd7,
        S_7     = 4'd8,
        S_8     = 4'd9,
        S_9     = 4'd10,
        S_10    = 4'd11,
        S_11    = 4'd12
    } state_t;

    state_t state, next_state;

    // ------------------------------------------------------------
    // State register
    // ------------------------------------------------------------
    always_ff @(posedge clk) begin
        state <= next_state;
    end

    // ------------------------------------------------------------
    // Next-state logic
    // ------------------------------------------------------------
    always_comb begin
        next_state = state; // default

        case (state)
            S_IDLE: begin
                if (Sys_start)
                    next_state = S_READY;
            end
            S_READY:   next_state = S_1;
            S_1:   next_state = S_2;
            S_2:   next_state = S_3;
            S_3:   next_state = S_4;
            S_4:   next_state = S_5;
            S_5:   next_state = S_6;
            S_6:   next_state = S_7;
            S_7:   next_state = S_8;
            S_8:   next_state = S_9;
            S_9:   next_state = S_10;
            S_10:  next_state = S_11;
            S_11:  next_state = S_IDLE;
            default: next_state = S_IDLE;
        endcase
    end

    // ------------------------------------------------------------
    // Output control logic (Moore style)
    // ------------------------------------------------------------
    always_comb begin
        // Defaults
        PE_valid = 16'b0;
        Q_en     = 8'b0;

        case (state)
            S_IDLE: begin
                PE_valid = 16'b0000_0000_0000_0000;
                Q_en     = 8'b0000_0000;
            end
            
            S_READY: begin
                PE_valid = 16'b0000_0000_0000_0000;
                Q_en     = 8'b0001_0001;
            end

            S_1: begin
                
                PE_valid = 16'b0000_0000_0000_0001;//0 is valid
                Q_en     = 8'b0011_0011;//0 and 4 is valid
            end

            S_2: begin
                
                PE_valid = 16'b0000_0000_0001_0011; 
                Q_en     = 8'b0111_0111;
            end

            S_3: begin
               
                PE_valid = 16'b0000_0001_0011_0111;
                Q_en     = 8'b1111_1111;
            end

            S_4: begin
                
                PE_valid = 16'b0001_0011_0111_1111;
                Q_en     = 8'b1110_1110;
            end

            S_5: begin
                PE_valid = 16'b0011_0111_1111_1110;
                Q_en     = 8'b1100_1100;
            end

            S_6: begin
                PE_valid = 16'b0111_1111_1110_1100;
                Q_en     = 8'b1000_1000;
            end

            S_7: begin
                PE_valid = 16'b1111_1110_1100_1000;
                Q_en     = 8'b0000_0000;
            end

            S_8: begin
                PE_valid = 16'b1110_1100_1000_0000;
                Q_en     = 8'b0000_0000;
            end

            S_9: begin
                PE_valid = 16'b1100_1000_0000_0000;
                Q_en     = 8'b0000_0000;
            end

            S_10: begin
                PE_valid = 16'b1000_0000_0000_0000;
                Q_en     = 8'b0000_0000;
                array_done = 1'b0;
            end
           S_11: begin
                PE_valid = 16'b0000_0000_0000_0000;
                Q_en     = 8'b0000_0000;
                array_done = 1'b1;
            end

            default: begin
                PE_valid = 16'b0;
                Q_en     = 8'b0;
            end
        endcase
    end

endmodule



