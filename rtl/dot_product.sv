`timescale 1ns/1ps
module dot_product #(
    parameter IN_WIDTH  = 32,
    parameter OUT_WIDTH = 64
)(
    input  logic clk,
    input  logic rst,
    input  logic start,
    // Entradas individuais
    input  logic [IN_WIDTH-1:0] a0,
    input  logic [IN_WIDTH-1:0] a1,
    input  logic [IN_WIDTH-1:0] a2,
    input  logic [IN_WIDTH-1:0] a3,
    input  logic [IN_WIDTH-1:0] a4,
    input  logic [IN_WIDTH-1:0] a5,
    input  logic [IN_WIDTH-1:0] a6,
    input  logic [IN_WIDTH-1:0] a7,
    input  logic [IN_WIDTH-1:0] b0,
    input  logic [IN_WIDTH-1:0] b1,
    input  logic [IN_WIDTH-1:0] b2,
    input  logic [IN_WIDTH-1:0] b3,
    input  logic [IN_WIDTH-1:0] b4,
    input  logic [IN_WIDTH-1:0] b5,
    input  logic [IN_WIDTH-1:0] b6,
    input  logic [IN_WIDTH-1:0] b7,
    output logic [OUT_WIDTH-1:0] result,
    output logic done
);

    localparam N = 8; // número de elementos

    // Arrays internos para facilitar o cálculo
    logic [IN_WIDTH-1:0] a_array [0:N-1];
    logic [IN_WIDTH-1:0] b_array [0:N-1];

    assign a_array[0] = a0;
    assign a_array[1] = a1;
    assign a_array[2] = a2;
    assign a_array[3] = a3;
    assign a_array[4] = a4;
    assign a_array[5] = a5;
    assign a_array[6] = a6;
    assign a_array[7] = a7;

    assign b_array[0] = b0;
    assign b_array[1] = b1;
    assign b_array[2] = b2;
    assign b_array[3] = b3;
    assign b_array[4] = b4;
    assign b_array[5] = b5;
    assign b_array[6] = b6;
    assign b_array[7] = b7;

    // Estados simples
    typedef enum logic [1:0] {S_IDLE=0, S_CALC=1, S_DONE=2} state_t;
    state_t state, state_n;

    // Registradores
    logic [$clog2(N)-1:0] idx, idx_n;
    logic [OUT_WIDTH-1:0] acc, acc_n;

    // State register
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_IDLE;
            idx   <= 0;
            acc   <= 0;
        end else begin
            state <= state_n;
            idx   <= idx_n;
            acc   <= acc_n;
        end
    end

    // Next state logic
    always_comb begin
        state_n = state;
        idx_n   = idx;
        acc_n   = acc;
        done    = 0;

        case(state)
            S_IDLE: begin
                if (start) begin
                    state_n = S_CALC;
                    idx_n   = 0;
                    acc_n   = 0;
                end
            end

            S_CALC: begin
                acc_n = acc + $signed(a_array[idx]) * $signed(b_array[idx]);
                /* verilator lint_off WIDTHEXPAND */
		if (idx == N-1) begin
		/* verilator lint_on WIDTHEXPAND */
                    state_n = S_DONE;
                end else begin
                    idx_n = idx + 1;
                end
            end

            S_DONE: begin
                done = 1;
                if (!start) state_n = S_IDLE;
            end

            default: state_n = S_IDLE;
        endcase
    end

    assign result = acc;

endmodule

