class axi_lite_scoreboard extends uvm_component;
  `uvm_component_utils(axi_lite_scoreboard)

  localparam int MODE1_INPUT_WORDS  = 276;
  localparam int MODE1_KERNEL_WORDS = 84;
  localparam int MODE1_OUT_CH       = 4;
  localparam int MODE1_OUT_LEN      = 256;
  localparam int MAX_MISMATCH_LOGS  = 20;

  uvm_analysis_imp #(axi_lite_item, axi_lite_scoreboard) analysis_export;

  virtual myip_mem_if mem_vif;
  bit enable_dpi_compare;
  int input_model[MODE1_INPUT_WORDS];
  int kernel_model[MODE1_KERNEL_WORDS];

  // Constructor: creates the AXI analysis export used by the monitor.
  function new(string name = "axi_lite_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    analysis_export = new("analysis_export", this);
  endfunction

  // Build phase: reads optional knobs and grabs the memory interface for DPI
  // numeric checking when a conv1d test enables it.
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(bit)::get(this, "", "enable_dpi_compare", enable_dpi_compare)) begin
      enable_dpi_compare = 1'b0;
    end

    if (enable_dpi_compare) begin
      if (!uvm_config_db#(virtual myip_mem_if)::get(null, "uvm_test_top", "mem_vif", mem_vif)) begin
        `uvm_fatal("SB/NOMEMVIF", "DPI compare is enabled, but myip_mem_if was not found")
      end
    end
  endfunction

  // Run phase: waits until the system sequence has finished using the output
  // BRAM port, then compares all mode1 output words against the DPI model.
  task run_phase(uvm_phase phase);
    uvm_event outputs_ready_ev;

    if (!enable_dpi_compare) begin
      return;
    end

    phase.raise_objection(this, "Conv1D DPI scoreboard compare running");
    outputs_ready_ev = uvm_event_pool::get_global("conv1d_outputs_ready_for_scoreboard");
    outputs_ready_ev.wait_trigger();

    build_mode1_reference_vectors();
    compare_mode1_outputs();
    phase.drop_objection(this, "Conv1D DPI scoreboard compare complete");
  endtask

  // Write callback: checks AXI-Lite transaction legality and response status.
  function void write(axi_lite_item tr);
    bit [3:0] mode_bits;

    if (tr.is_write) begin
      if (!(tr.addr inside {4'h0, 4'h4, 4'h8, 4'hC})) begin
        `uvm_error("SB", $sformatf("Unexpected write address: 0x%0h", tr.addr))
      end

      // Control register sanity checks.
      if (tr.addr == 4'h0) begin
        mode_bits = tr.data[6:3];
        if (!$onehot0(mode_bits)) begin
          `uvm_error("SB", $sformatf("Illegal mode encoding at CTRL write: mode=%b", mode_bits))
        end
        if (tr.data[1] && tr.data[2]) begin
          `uvm_error("SB", "CTRL write drives kernel_in and data_in high at the same time")
        end
      end

      if (tr.resp != 2'b00) begin
        `uvm_error("SB", $sformatf("Write RESP error at addr 0x%0h, resp=%0b", tr.addr, tr.resp))
      end
    end
    else begin
      if (!(tr.addr inside {4'h0, 4'h4, 4'h8, 4'hC})) begin
        `uvm_error("SB", $sformatf("Unexpected read address: 0x%0h", tr.addr))
      end

      if (tr.resp != 2'b00) begin
        `uvm_error("SB", $sformatf("Read RESP error at addr 0x%0h, resp=%0b", tr.addr, tr.resp))
      end

      // Status registers are designed as {32{status_bit}}.
      if ((tr.addr inside {4'h0, 4'h4, 4'h8, 4'hC}) &&
          !(tr.rdata inside {32'h0000_0000, 32'hFFFF_FFFF})) begin
        `uvm_error("SB", $sformatf("Status register read has non-boolean pattern: addr=0x%0h data=0x%08h", tr.addr, tr.rdata))
      end
    end
  endfunction

  // Reference-vector builder: mirrors the deterministic stimulus currently used
  // by myip_conv1d_seq for mode1.
  function void build_mode1_reference_vectors();
    for (int i = 0; i < MODE1_INPUT_WORDS; i++) begin
      input_model[i] = i + 3;
    end

    for (int i = 0; i < MODE1_KERNEL_WORDS; i++) begin
      kernel_model[i] = i + 1;
    end
  endfunction

  // Numeric checker: reads each output BRAM word and compares it with the C++
  // golden model result returned through DPI.
  task automatic compare_mode1_outputs();
    logic [31:0] out_word;
    int actual;
    int expected;
    int mismatch_count;

    mismatch_count = 0;

    for (int ch = 0; ch < MODE1_OUT_CH; ch++) begin
      for (int idx = 0; idx < MODE1_OUT_LEN; idx++) begin
        mem_vif.read_output_word((ch * MODE1_OUT_LEN) + idx, out_word);
        actual = $signed(out_word);
        expected = conv1d_layer1_rtl_word(input_model, kernel_model, ch, idx);

        if (actual != expected) begin
          mismatch_count++;
          if (mismatch_count <= MAX_MISMATCH_LOGS) begin
            `uvm_error("SB/DPI", $sformatf(
              "Mode1 output mismatch ch=%0d idx=%0d addr=%0d actual=%0d expected=%0d raw=0x%08h",
              ch, idx, (ch * MODE1_OUT_LEN) + idx, actual, expected, out_word))
          end
        end
      end
    end

    if (mismatch_count == 0) begin
      `uvm_info("SB/DPI", "Mode1 DPI numeric compare passed for all 1024 output words", UVM_LOW)
    end
    else begin
      `uvm_error("SB/DPI", $sformatf(
        "Mode1 DPI numeric compare found %0d mismatches; first %0d were logged",
        mismatch_count, MAX_MISMATCH_LOGS))
    end
  endtask
endclass
