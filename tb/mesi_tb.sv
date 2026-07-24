`timescale 1ns/1ps

module mesi_tb;

    localparam logic [1:0] MODIFIED  = 2'd0;
    localparam logic [1:0] EXCLUSIVE = 2'd1;
    localparam logic [1:0] SHARED    = 2'd2;
    localparam logic [1:0] INVALID   = 2'd3;

    logic clk;
    logic reset;
    logic PW;
    logic PR;
    logic BW;
    logic BR;
    logic S;
    logic [1:0] state;
    int unsigned checks = 0;
    int unsigned failures = 0;

    mesi_fsm dut (
        .clk,
        .reset,
        .PW,
        .PR,
        .BW,
        .BR,
        .S,
        .state
    );

    always #5 clk = ~clk;

    task automatic expect_state(input logic [1:0] expected, input string label);
        checks++;
        if (state !== expected) begin
            failures++;
            $error("%s: expected state %0d, got %b", label, expected, state);
        end
    endtask

    task automatic apply_and_check(
        input logic pw,
        input logic pr,
        input logic bw,
        input logic br,
        input logic shared,
        input logic [1:0] expected,
        input string label
    );
        @(negedge clk);
        PW = pw;
        PR = pr;
        BW = bw;
        BR = br;
        S = shared;

        @(posedge clk);
        #1;
        expect_state(expected, label);

        @(negedge clk);
        PW = 1'b0;
        PR = 1'b0;
        BW = 1'b0;
        BR = 1'b0;
        S = 1'b0;
    endtask

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        PW = 1'b0;
        PR = 1'b0;
        BW = 1'b0;
        BR = 1'b0;
        S = 1'b0;

        $dumpfile("build/waves/mesi_tb.vcd");
        $dumpvars(0, mesi_tb);

        repeat (2) @(posedge clk);
        #1;
        expect_state(INVALID, "reset initializes INVALID");
        reset = 1'b0;

        apply_and_check(0, 0, 0, 0, 0, INVALID, "I + idle -> I");
        apply_and_check(0, 1, 0, 0, 0, EXCLUSIVE, "I + PR without sharers -> E");
        apply_and_check(0, 0, 0, 0, 0, EXCLUSIVE, "E + idle -> E");
        apply_and_check(0, 1, 0, 0, 0, EXCLUSIVE, "E + PR -> E");
        apply_and_check(0, 0, 0, 1, 0, SHARED, "E + BR -> S");
        apply_and_check(0, 0, 0, 0, 0, SHARED, "S + idle -> S");
        apply_and_check(0, 0, 0, 1, 0, SHARED, "S + BR -> S");
        apply_and_check(1, 0, 0, 0, 0, MODIFIED, "S + PW -> M");
        apply_and_check(0, 0, 0, 0, 0, MODIFIED, "M + idle -> M");
        apply_and_check(0, 1, 0, 0, 0, MODIFIED, "M + PR -> M");
        apply_and_check(1, 0, 0, 0, 0, MODIFIED, "M + PW -> M");
        apply_and_check(0, 0, 0, 1, 0, SHARED, "M + BR -> S");
        apply_and_check(0, 0, 1, 0, 0, INVALID, "S + BW -> I");
        apply_and_check(1, 0, 0, 0, 0, MODIFIED, "I + PW without sharers -> M");
        apply_and_check(0, 0, 1, 0, 0, INVALID, "M + BW -> I");
        apply_and_check(0, 1, 0, 0, 1, SHARED, "I + PR with sharers -> S");
        apply_and_check(0, 1, 0, 0, 0, SHARED, "S + PR -> S");
        apply_and_check(1, 0, 0, 0, 0, MODIFIED, "S + PW -> M");
        apply_and_check(0, 0, 1, 0, 0, INVALID, "M + BW -> I");
        apply_and_check(1, 0, 0, 0, 1, MODIFIED, "I + PW with sharers -> M");

        @(negedge clk);
        reset = 1'b1;
        @(posedge clk);
        #1;
        expect_state(INVALID, "mid-test reset initializes INVALID");
        reset = 1'b0;

        apply_and_check(0, 1, 0, 0, 0, EXCLUSIVE, "I + PR without sharers -> E");
        apply_and_check(0, 0, 1, 0, 0, INVALID, "E + BW -> I");
        apply_and_check(0, 1, 0, 0, 0, EXCLUSIVE, "I + PR without sharers -> E");
        apply_and_check(1, 0, 0, 0, 0, MODIFIED, "E + PW -> M");
        apply_and_check(0, 0, 1, 0, 0, INVALID, "M + BW -> I");
        apply_and_check(0, 0, 0, 1, 0, INVALID, "I + BR -> I");
        apply_and_check(0, 0, 1, 0, 0, INVALID, "I + BW -> I");

        if (failures != 0) begin
            $fatal(1, "MESI test failed: %0d of %0d checks failed", failures, checks);
        end

        $display("MESI test passed: %0d checks", checks);
        $finish;
    end

endmodule
