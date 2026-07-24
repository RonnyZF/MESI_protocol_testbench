`timescale 1ns/1ps

module mesi_fsm (
    input  logic       clk,
    input  logic       reset,
    input  logic       PW,
    input  logic       PR,
    input  logic       BW,
    input  logic       BR,
    input  logic       S,
    output logic [1:0] state
);

    localparam logic [1:0] MODIFIED  = 2'd0;
    localparam logic [1:0] EXCLUSIVE = 2'd1;
    localparam logic [1:0] SHARED    = 2'd2;
    localparam logic [1:0] INVALID   = 2'd3;

    logic [1:0] next_state;

    always_comb begin
        next_state = state;

        unique case (state)
            INVALID: begin
                if (BW || BR)
                    next_state = INVALID;
                else if (PR)
                    next_state = S ? SHARED : EXCLUSIVE;
                else if (PW)
                    next_state = MODIFIED;
            end

            SHARED: begin
                if (PR || BR)
                    next_state = SHARED;
                else if (BW)
                    next_state = INVALID;
                else if (PW)
                    next_state = MODIFIED;
            end

            EXCLUSIVE: begin
                if (PR)
                    next_state = EXCLUSIVE;
                else if (BW)
                    next_state = INVALID;
                else if (BR)
                    next_state = SHARED;
                else if (PW)
                    next_state = MODIFIED;
            end

            MODIFIED: begin
                if (PR || PW)
                    next_state = MODIFIED;
                else if (BR)
                    next_state = SHARED;
                else if (BW)
                    next_state = INVALID;
            end

            default: next_state = INVALID;
        endcase
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            state <= INVALID;
        else
            state <= next_state;
    end

endmodule
