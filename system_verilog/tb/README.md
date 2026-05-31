# UVM verification environment (system-level)

This testbench now targets `hdl/myip_v1_0.v` and exercises the real datapath including:
- `src/Input_sft_reg.v`
- `src/Conv1D.v`

## Structure
- `uvm/axi_lite_if.sv`: AXI-Lite master interface
- `uvm/myip_mem_if.sv`: external BRAM-load/read interface and probe flags
- `uvm/axi_lite_pkg.sv`: UVM package
- `uvm/myip_virtual_sequencer.sv`: virtual sequencer that coordinates lower-level sequencers
- `uvm/myip_system_vseq.sv`: virtual sequence that runs AXI smoke traffic before the Conv1D flow
- `uvm/myip_conv1d_seq.sv`: load kernel/input, start op, poll done, check probes/output
- `uvm/myip_conv1d_test.sv`: system test
- `models/blk_mem_gen_*.v`: behavioral BRAM models for simulation
- `tb_top.sv`: top-level testbench
- `VERIF_PLAN.md`: feature matrix (stimulus/checker/coverage) and closure rules

## Run (Questa)
From `tb/`:

```powershell
make run
```

Default test is `myip_conv1d_test`.

To run and save coverage database:

```powershell
make run_cov
```

## What this test validates
- AXI-Lite control/status path
- Virtual sequence ordering (`axi_lite_smoke_seq` first, then `myip_conv1d_seq`)
- Kernel and input loading flow
- Convolution start and completion (`output_done`)
- `Input_sft_reg` activation (`dut.shf_op_st` observed)
- `Conv1D` activation (`dut.done` pulse and non-zero `dut.OutData` observed)
- Output BRAM contains non-zero data (first 16 words sanity check)
- Functional coverage from `axi_lite_cov_subscriber` (transaction/control/status)
