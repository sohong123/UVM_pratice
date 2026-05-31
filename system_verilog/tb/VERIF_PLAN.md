# Verification Plan (Conv1D UVM)

## Scope
Target DUT: `hdl/myip_v1_0.v`  
Focus: AXI-Lite control/status, load flow, Conv1D datapath activation, output validation flow.

## Feature Matrix
| ID | Feature | Stimulus (how to hit) | Checker (how to judge) | Coverage (proof of hit) | Status |
|---|---|---|---|---|---|
| F1 | Mode1 normal flow | `myip_conv1d_seq`: reset -> mode1 -> kernel load(84) -> input load(276) -> `op_st` | Sequence checks timeout for `kernel_done/input_done/output_done`; output BRAM first 16 words non-zero | `mode1`, `mode1 x op_st`, status reads of `kernel_done/input_done/output_done` in `axi_lite_cov_subscriber` | Implemented (sanity) |
| F2 | Mode2/3/4 normal flow | Add `myip_conv_mode234_seq` (same flow with each mode data size) | Same as F1 + per-mode expected output length check | `mode2/mode3/mode4` bins and `mode x op_st` cross | TODO |
| F3 | Reset interruption | Add `myip_reset_midrun_seq`: assert reset during load/compute | Assert internal state returns to idle; status cleared/restarts correctly | Reset timing bins: reset during kernel/data/compute | TODO |
| F4 | Illegal start sequence | Add `myip_illegal_start_seq`: `op_st` before full load | Check no false done, or correct error behavior per spec | Illegal flow bins: `op_st` without `kernel_done/input_done` | TODO |
| F5 | AXI-Lite protocol sanity | Existing smoke and conv seq read/write ctrl/status registers | `axi_lite_scoreboard`: response must be `OKAY` | `read/write x addr`, `resp` bins | Implemented |
| F6 | End-to-end numeric correctness | Reuse mode sequences with golden expected vectors | Scoreboard compares output BRAM vs expected (`exact`/tolerance by fixed-point rule) | Coverage bins for compare pass/fail per mode | TODO (high priority) |

## Current Mapping to Files
- Stimulus:
  - `tb/uvm/myip_system_vseq.sv` (system-level ordering: AXI smoke -> Conv1D flow)
  - `tb/uvm/myip_conv1d_seq.sv` (F1, partial F5)
  - `tb/uvm/axi_lite_smoke_seq.sv` (F5)
- Checker:
  - `tb/uvm/myip_conv1d_seq.sv` (sanity checks for done/probes/non-zero output)
  - `tb/uvm/axi_lite_scoreboard.sv` (AXI response checks)
- Coverage:
  - `tb/uvm/axi_lite_cov_subscriber.sv` (`axi_tr_cg`, `ctrl_cg`, `status_read_cg`)

## Closure Rules
1. Every feature must have at least 1 pass test and 1 negative/corner test (if applicable).
2. Every functional coverage bin must map to at least one named test.
3. No feature is "closed" without a checker (coverage-only is not enough).
4. F6 numeric compare must be complete before sign-off.

## Next Implementation Order
1. F6 golden compare scoreboard (mode1 first).
2. F2 mode2/3/4 sequences and coverage closure.
3. F3 reset-midrun tests + assertions.
4. F4 illegal-flow tests.
