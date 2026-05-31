class myip_conv1d_seq extends axi_lite_base_seq;
  `uvm_object_utils(myip_conv1d_seq)

  virtual myip_mem_if mem_vif;

  // Constructor: keeps the sequence factory-friendly and gives it a stable
  // default name for UVM reports.
  function new(string name = "myip_conv1d_seq");
    super.new(name);
  endfunction

  // Writes the DUT control register through AXI-Lite using the common base
  // sequence helper.
  task automatic write_ctrl(input bit rst, input bit kernel_in, input bit data_in, input bit mode1, input bit op_st);
    bit [31:0] ctrl;
    bit [1:0]  resp;

    ctrl = 32'h0;
    ctrl[0] = rst;
    ctrl[1] = kernel_in;
    ctrl[2] = data_in;
    ctrl[3] = mode1;
    ctrl[7] = op_st;
    do_write(4'h0, ctrl, resp);
    if (resp != 2'b00) begin
      `uvm_fatal("SEQ", $sformatf("CTRL write failed, resp=%0b", resp))
    end
  endtask

  // Polls a status register until it becomes non-zero or the timeout expires.
  task automatic poll_status_nonzero(input bit [3:0] addr, input int unsigned timeout_cycles, output bit hit);
    bit [31:0] rdata;
    bit [1:0]  resp;
    int unsigned i;

    hit = 0;
    for (i = 0; i < timeout_cycles; i++) begin
      do_read(addr, rdata, resp);
      if (resp != 2'b00) begin
        `uvm_fatal("SEQ", $sformatf("Status read failed at addr=0x%0h, resp=%0b", addr, resp))
      end
      if (rdata != 32'h0) begin
        hit = 1;
        return;
      end
      @(posedge mem_vif.clk);
    end
  endtask

  // Main system sequence: resets the DUT, loads deterministic mode1
  // kernel/input data, starts convolution, and checks basic completion probes.
  task body();
    bit status_hit;
    logic [31:0] out_word;
    int unsigned i;
    int unsigned nonzero_out_cnt;

    if (!uvm_config_db#(virtual myip_mem_if)::get(null, "uvm_test_top", "mem_vif", mem_vif)) begin
      `uvm_fatal("NOMEMVIF", "myip_mem_if not found in config DB")
    end

    // Reset DUT logic via AXI control bit.
    write_ctrl(1'b1, 1'b0, 1'b0, 1'b0, 1'b0);
    repeat (4) @(posedge mem_vif.clk);
    write_ctrl(1'b0, 1'b0, 1'b0, 1'b1, 1'b0);

    // Load 84 kernel words for mode1.
    write_ctrl(1'b0, 1'b1, 1'b0, 1'b1, 1'b0);
    for (i = 0; i < 84; i++) begin
      mem_vif.write_kernel_word(i, i + 1);
    end
    write_ctrl(1'b0, 1'b0, 1'b0, 1'b1, 1'b0);
    poll_status_nonzero(4'h8, 200, status_hit);
    if (!status_hit) begin
      `uvm_fatal("SEQ", "kernel_done did not assert")
    end

    // Load 276 input words for mode1.
    write_ctrl(1'b0, 1'b0, 1'b1, 1'b1, 1'b0);
    for (i = 0; i < 276; i++) begin
      mem_vif.write_input_word(i, i + 3);
    end
    write_ctrl(1'b0, 1'b0, 1'b0, 1'b1, 1'b0);
    poll_status_nonzero(4'hC, 300, status_hit);
    if (!status_hit) begin
      `uvm_fatal("SEQ", "input_done did not assert")
    end

    // Start convolution.
    write_ctrl(1'b0, 1'b0, 1'b0, 1'b1, 1'b1);
    poll_status_nonzero(4'h0, 12000, status_hit);
    if (!status_hit) begin
      `uvm_fatal("SEQ", "output_done did not assert")
    end

    if (!mem_vif.saw_shift_start) begin
      `uvm_fatal("SEQ", "Input_sft_reg path was not triggered (shf_op_st never asserted)")
    end
    if (!mem_vif.saw_conv_done) begin
      `uvm_fatal("SEQ", "Conv1D path was not triggered (done pulse never observed)")
    end
    if (!mem_vif.saw_out_nonzero) begin
      `uvm_fatal("SEQ", "Conv1D OutData never became non-zero")
    end
    if (!mem_vif.saw_alldone) begin
      `uvm_fatal("SEQ", "alldone was never observed")
    end

    nonzero_out_cnt = 0;
    for (i = 0; i < 16; i++) begin
      mem_vif.read_output_word(i, out_word);
      if (out_word != 32'h0) begin
        nonzero_out_cnt++;
      end
    end
    if (nonzero_out_cnt == 0) begin
      `uvm_fatal("SEQ", "Output BRAM first 16 words are all zero")
    end

    // Clear op_st after completion.
    write_ctrl(1'b0, 1'b0, 1'b0, 1'b1, 1'b0);

    // Notify the scoreboard after this sequence is done driving the output
    // BRAM read port, so the DPI checker can safely read all result words.
    uvm_event_pool::get_global("conv1d_outputs_ready_for_scoreboard").trigger();
    `uvm_info("SEQ", "Conv1D system sequence completed", UVM_LOW)
  endtask
endclass
