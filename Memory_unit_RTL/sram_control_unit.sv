module tpu_sram_control #(
    parameter ADDR_WIDTH = 10,
    parameter BASE_A     = 0,
    parameter BASE_B     = 512
)(
    input  logic clk,
    input  logic rst,

    // =========================
    // Write enable inputs (can be treated as "data ready")
    // =========================
    input  logic we_a_in,
    input  logic we_b_in,

    // =========================
    // Mapper control (READ)
    // =========================
    input  logic mapper_ready,

    // =========================
    // SRAM PORT A
    // =========================
    output logic                   we_a,
    output logic                   rd_a,
    output logic [ADDR_WIDTH-1:0]  addr_a,

    // =========================
    // SRAM PORT B
    // =========================
    output logic                   we_b,
    output logic                   rd_b,
    output logic [ADDR_WIDTH-1:0]  addr_b,
    
    //driving dut
    output logic                   w_en
);

    // ============================================================
    // POINTERS
    // ============================================================
    logic [ADDR_WIDTH-1:0] wr_ptr_a, wr_ptr_b;
    logic [ADDR_WIDTH-1:0] rd_ptr_a, rd_ptr_b;

    // ============================================================
    // WRITE FSM
    // ============================================================
    typedef enum logic [1:0] {WR_IDLE, WR_A, WR_B} wr_state_t;
    wr_state_t wr_state, wr_state_n;

    // Write state & pointer update
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_state <= WR_IDLE;
            wr_ptr_a <= BASE_A;
            wr_ptr_b <= BASE_B;
        end else begin
            wr_state <= wr_state_n;

            case (wr_state)
                WR_A: if (we_a_in) wr_ptr_a <= wr_ptr_a + 1;
                WR_B: if (we_b_in) wr_ptr_b <= wr_ptr_b + 1;
                default: ;
            endcase
        end
    end

    // Write FSM combinational logic
    always_comb begin
        // defaults
        we_a = 1'b0;
        we_b = 1'b0;
        wr_state_n = wr_state;

        case (wr_state)
            WR_IDLE: begin
                if (we_a_in)
                    wr_state_n = WR_A;
                else if (we_b_in)
                    wr_state_n = WR_B;
            end

            WR_A: begin
                we_a = 1'b1;
                wr_state_n = WR_IDLE; // back to idle after a write
            end

            WR_B: begin
                we_b = 1'b1;
                wr_state_n = WR_IDLE; // back to idle after a write
            end

            default: wr_state_n = WR_IDLE;
        endcase
    end

    // ============================================================
    // ADDRESSES
    // ============================================================
    assign addr_a = we_a ? wr_ptr_a : rd_ptr_a;
    assign addr_b = we_b ? wr_ptr_b : rd_ptr_b;

    // ============================================================
    // READ FSM
    // ============================================================
    typedef enum logic [1:0] {RD_ZERO, RD_IDLE, RD_READY} rd_state_t;
    rd_state_t rd_state, rd_state_n;

    // Read state & pointer update
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            rd_state <= RD_ZERO;
            rd_ptr_a <= BASE_A;
            rd_ptr_b <= BASE_B;
        end else begin
            rd_state <= rd_state_n;

            if (rd_state == RD_READY) begin
                rd_ptr_a <= rd_ptr_a + 1;
                rd_ptr_b <= rd_ptr_b + 1;
            end
        end
    end

    // Read FSM combinational logic
    always_comb begin
        rd_a = 1'b0;
        rd_b = 1'b0;
        rd_state_n = rd_state;

        case (rd_state)
            RD_ZERO: if (mapper_ready) rd_state_n = RD_READY;
            RD_IDLE: if (mapper_ready) rd_state_n = RD_READY;
            RD_READY: begin
                rd_a = 1'b1;
                rd_b = 1'b1;
                rd_state_n = RD_IDLE;
            end
            default: rd_state_n = RD_IDLE;
        endcase
    end
    and g1 (w_en, rd_a, rd_b);

endmodule
