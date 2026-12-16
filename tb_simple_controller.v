// -----------------------------------------------------------------------------
// tb_simple_controller.v  - self-checking testbench (simulation only, not synthesizable)
//
// Part 1: replays all 16 rows of practice-data.csv and compares y with
//         expected_output. Each row is applied, one clock edge is given, then y is checked.
// Part 2: three extra labelled synthetic cases required by the task:
//         V01 normal input, V02 missing input (X), V03 constraint violation.
// All results are printed as PASS/FAIL lines so they can be copied into the
// validation CSV as evidence.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_simple_controller;

    reg  clk = 0;
    reg  reset, enable, input_a, input_b;
    wire y;

    simple_controller dut (
        .clk(clk), .reset(reset), .enable(enable),
        .input_a(input_a), .input_b(input_b), .y(y)
    );

    always #5 clk = ~clk;   // 100 MHz

    integer fd, rc, line_no;
    integer r_i, e_i, a_i, b_i, exp_i;
    reg [23:0] case_id;     // 3 ASCII chars, e.g. "T01"
    integer pass_cnt, fail_cnt;
    reg [8*80-1:0] header;

    task apply_and_check;
        input [8*20-1:0] name;
        input r, e, a, b;
        input expected;     // may be 1'bx
        begin
            reset = r; enable = e; input_a = a; input_b = b;
            @(posedge clk); #1;
            if (y === expected) begin
                $display("PASS %0s  reset=%b enable=%b a=%b b=%b expected=%b observed=%b",
                         name, r, e, a, b, expected, y);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("FAIL %0s  reset=%b enable=%b a=%b b=%b expected=%b observed=%b",
                         name, r, e, a, b, expected, y);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    initial begin
        pass_cnt = 0; fail_cnt = 0;
        reset = 1; enable = 0; input_a = 0; input_b = 0;
        repeat (2) @(posedge clk);

        // ---------------- Part 1: practice-data.csv ----------------
        $display("=== Part 1: practice-data.csv (16 rows) ===");
        fd = $fopen("practice-data.csv", "r");
        if (fd == 0) begin
            $display("ERROR: cannot open practice-data.csv (run from the folder containing all files)");
            $finish;
        end
        rc = $fgets(header, fd);          // skip header row
        line_no = 0;
        while (!$feof(fd)) begin
            rc = $fscanf(fd, "%3s,%d,%d,%d,%d,%d\n", case_id, r_i, e_i, a_i, b_i, exp_i);
            if (rc == 6) begin
                line_no = line_no + 1;
                apply_and_check(case_id, r_i[0], e_i[0], a_i[0], b_i[0], exp_i[0]);
            end
        end
        $fclose(fd);
        $display("Rows replayed from CSV: %0d", line_no);

        // ---------------- Part 2: validation cases ----------------
        $display("=== Part 2: validation cases ===");
        // V01 normal input: all conditions met -> y must be 1
        apply_and_check("V01_normal", 0, 1, 1, 1, 1'b1);
        // V02 missing input: input_a is unknown (X) with the others = 1.
        //     Design does NOT silently replace missing values; X must propagate.
        apply_and_check("V02_missing_a", 0, 1, 1'bx, 1, 1'bx);
        // V03 constraint violation: reset and enable asserted together
        //     (documented constraint: enable should not be driven during reset).
        //     Defined behaviour: reset wins, y must be 0.
        apply_and_check("V03_reset_and_en", 1, 1, 1, 1, 1'b0);

        $display("=== SUMMARY: %0d passed, %0d failed ===", pass_cnt, fail_cnt);
        if (fail_cnt == 0) $display("ALL TESTS PASSED"); else $display("SOME TESTS FAILED");
        $finish;
    end

endmodule
