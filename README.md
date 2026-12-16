# SWYNEX Task 02 - Write Verilog

Simulated digital controller (synthetic practice project, not a real client engagement).
All data in this repository is synthetic and supplied by the task (`practice-data.csv`).
No passwords, keys, personal data or confidential files are included.

## What the module does

`simple_controller.v` is a small synthesizable module with a registered output and a synchronous, active-high reset.

| reset | enable | input_a | input_b | y (after next clock edge) |
|-------|--------|---------|---------|---------------------------|
| 1     | x      | x       | x       | 0 (reset has priority)    |
| 0     | 0      | x       | x       | 0                         |
| 0     | 1      | 1       | 1       | 1                         |
| 0     | 1      | any other a/b | | 0                         |

This truth table was derived from all 16 rows of `practice-data.csv`: `expected_output` is 1 only in row T08.

## Files in this repository

| File | Purpose |
|------|---------|
| `simple_controller.v` | Verilog source (deliverable) |
| `tb_simple_controller.v` | Self-checking testbench |
| `practice-data.csv` | Original supplied input (unchanged copy) |
| `data-dictionary.csv` | Original supplied field descriptions (unchanged copy) |
| `validation-template.csv` | Original blank template (unchanged copy) |
| `validation-completed.csv` | Filled validation record |
| `simulation_log.txt` | Raw simulator output (evidence) |
| `mutation_check_log.txt` | Evidence that the testbench detects a broken design |
| `synthesis_log.txt` | Yosys synthesis report |

## Workflow (original input to output)

1. `practice-data.csv` (16 rows) is read directly by the testbench, so the supplied data is the test source.
2. Each row is applied to the module, one clock edge is given, and `y` is compared with `expected_output`.
3. Three extra labelled synthetic cases (normal, missing input, constraint violation) are run.
4. Results are printed as PASS/FAIL lines and copied into `validation-completed.csv`.

## How to reproduce

Tools used: Icarus Verilog 12.0 (simulation) and Yosys 0.33 (synthesis check) on Ubuntu 24.04.

Put all the files in one folder, open a terminal there and run:

```
iverilog -g2012 -o tb.vvp simple_controller.v tb_simple_controller.v
vvp tb.vvp
yosys -p "read_verilog simple_controller.v; synth -top simple_controller; stat"
```

The testbench opens `practice-data.csv` from the current folder, so run the commands in the folder that contains it.

## Results

- 16 of 16 practice rows matched `expected_output`.
- 3 of 3 extra validation cases passed (19 checks in total, 0 failures). See `simulation_log.txt`.
- Negative check: with reset priority removed from a copy of the design, the testbench reported 2 failures (T16, V03), so the tests can fail. See `mutation_check_log.txt`.
- Yosys synthesized the module to 3 cells: one AND, one inverted-OR gate and one flip-flop with synchronous reset. No errors. See `synthesis_log.txt`.

## Assumptions and decisions

- Ports are 1 bit wide, matching the 0/1 values in the CSV.
- The CSV rows have no clock, so a clock is added. Each row is applied for one clock edge and the output is read after it. This adds 1 cycle of latency compared with a purely combinational AND.
- Reset is synchronous and has priority over enable (supported by rows T13 to T16 where `expected_output` is 0).
- When `enable` is 0 the output is forced to 0 (supported by rows T01 to T04).
- Documented constraint: `enable` should not be driven while `reset` is asserted. If it is, reset wins and `y = 0`.
- Missing input: the module does not silently replace unknown values. With `input_a = x`, `enable = 1`, `input_b = 1`, the output is `x` in simulation. This is the expected result recorded in validation case T02.

## Limitations

- Only 1-bit inputs are supported; multi-bit or out-of-range CSV values (for example 2) are not modelled.
- The missing-input case is a simulation-only check (X propagation). Real hardware has no X; there the input would be a defined 0 or 1.
- Synthesis was checked only with Yosys generic cells, not with a technology library, so no timing or area numbers are claimed.
- No gate-level or timing simulation was done.
- The source of the output behaviour is the 16 supplied rows only; the task documents give no further specification.
