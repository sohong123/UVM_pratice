package axi_lite_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // DPI golden model entry point for mode1/layer1 Conv1 output words.
  // The C++ implementation lives in tb/dpi/conv1d_dpi.cpp.
  import "DPI-C" context function int conv1d_layer1_rtl_word(
    input int input_data[],
    input int kernel_data[],
    input int out_ch,
    input int out_idx
  );

  `include "axi_lite_item.sv"
  `include "axi_lite_sequencer.sv"
  `include "myip_virtual_sequencer.sv"
  `include "axi_lite_driver.sv"
  `include "axi_lite_monitor.sv"
  `include "axi_lite_agent.sv"
  `include "axi_lite_scoreboard.sv"
  `include "axi_lite_cov_subscriber.sv"
  `include "axi_lite_env.sv"
  `include "axi_lite_base_seq.sv"
  `include "axi_lite_smoke_seq.sv"
  `include "myip_conv1d_seq.sv"
  `include "myip_system_vseq.sv"
  `include "axi_lite_base_test.sv"
  `include "axi_lite_smoke_test.sv"
  `include "myip_conv1d_test.sv"
endpackage
