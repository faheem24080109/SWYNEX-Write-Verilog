// -----------------------------------------------------------------------------
// simple_controller.v
// SWYNEX VLSI Design Internship - Task 02: Write Verilog
// Simulated digital controller (synthetic practice project, not a real client).
//
// Behaviour (derived from practice-data.csv, all 16 rows):
//   y = 1  only when reset = 0 AND enable = 1 AND input_a = 1 AND input_b = 1
//   y = 0  in every other case; reset has priority over everything else.
//
// Design decisions:
//   * Output is registered (1 clock of latency) with a SYNCHRONOUS reset, which is
//     the usual style for a synthesizable controller output.
//   * Reset has priority over enable.
//   * All ports are 1 bit wide, matching the 0/1 values in the CSV.
//   * Only synthesizable constructs are used (no delays, no initial blocks, no ===).
// -----------------------------------------------------------------------------
module simple_controller (
    input  wire clk,
    input  wire reset,     // synchronous, active high
    input  wire enable,    // active high
    input  wire input_a,
    input  wire input_b,
    output reg  y          // matches expected_output in the CSV
);

    always @(posedge clk) begin
        if (reset)
            y <= 1'b0;
        else if (enable)
            y <= input_a & input_b;
        else
            y <= 1'b0;     // not enabled -> output is forced low (documented decision)
    end

endmodule
