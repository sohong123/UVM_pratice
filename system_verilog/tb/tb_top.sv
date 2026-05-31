`timescale 1ns/1ps

module tb_top;
  import uvm_pkg::*;
  import axi_lite_pkg::*;

  logic clk;
  logic rst_n;

  axi_lite_if #(.ADDR_WIDTH(4), .DATA_WIDTH(32)) axi_if (
    .ACLK(clk),
    .ARESETN(rst_n)
  );

  myip_mem_if mem_if (
    .clk(clk)
  );

  myip_v1_0 #(
    .C_S00_AXI_DATA_WIDTH(32),
    .C_S00_AXI_ADDR_WIDTH(4)
  ) dut (
    .addra0(mem_if.addra0),
    .clka0(mem_if.clka0),
    .dina0(mem_if.dina0),
    .douta0(mem_if.douta0),
    .ena0(mem_if.ena0),
    .wea0(mem_if.wea0),
    .addra1(mem_if.addra1),
    .clka1(mem_if.clka1),
    .dina1(mem_if.dina1),
    .douta1(mem_if.douta1),
    .ena1(mem_if.ena1),
    .wea1(mem_if.wea1),
    .addra2(mem_if.addra2),
    .clka2(mem_if.clka2),
    .dina2(mem_if.dina2),
    .douta2(mem_if.douta2),
    .ena2(mem_if.ena2),
    .wea2(mem_if.wea2),
    .s00_axi_aclk(clk),
    .s00_axi_aresetn(rst_n),
    .s00_axi_awaddr(axi_if.AWADDR),
    .s00_axi_awprot(axi_if.AWPROT),
    .s00_axi_awvalid(axi_if.AWVALID),
    .s00_axi_awready(axi_if.AWREADY),
    .s00_axi_wdata(axi_if.WDATA),
    .s00_axi_wstrb(axi_if.WSTRB),
    .s00_axi_wvalid(axi_if.WVALID),
    .s00_axi_wready(axi_if.WREADY),
    .s00_axi_bresp(axi_if.BRESP),
    .s00_axi_bvalid(axi_if.BVALID),
    .s00_axi_bready(axi_if.BREADY),
    .s00_axi_araddr(axi_if.ARADDR),
    .s00_axi_arprot(axi_if.ARPROT),
    .s00_axi_arvalid(axi_if.ARVALID),
    .s00_axi_arready(axi_if.ARREADY),
    .s00_axi_rdata(axi_if.RDATA),
    .s00_axi_rresp(axi_if.RRESP),
    .s00_axi_rvalid(axi_if.RVALID),
    .s00_axi_rready(axi_if.RREADY)
  );

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (!rst_n) begin
      mem_if.saw_shift_start <= 1'b0;
      mem_if.saw_conv_done   <= 1'b0;
      mem_if.saw_out_nonzero <= 1'b0;
      mem_if.saw_alldone     <= 1'b0;
    end
    else begin
      if (dut.shf_op_st) begin
        mem_if.saw_shift_start <= 1'b1;
      end
      if (dut.done) begin
        mem_if.saw_conv_done <= 1'b1;
      end
      if (dut.OutData != 37'sd0) begin
        mem_if.saw_out_nonzero <= 1'b1;
      end
      if (dut.alldone) begin
        mem_if.saw_alldone <= 1'b1;
      end
    end
  end

  // Mode control should be one-hot or all-zero.
  property p_mode_onehot0;
    @(posedge clk) disable iff (!rst_n)
      $onehot0({dut.mode4, dut.mode3, dut.mode2, dut.mode1});
  endproperty
  a_mode_onehot0: assert property (p_mode_onehot0)
    else $error("SVA: Illegal mode encoding detected.");

  // Kernel load and input load are expected to be mutually exclusive.
  property p_no_kernel_data_overlap;
    @(posedge clk) disable iff (!rst_n)
      !(dut.kernel_in && dut.data_in);  // 這邊檢查 kernel 跟 data_in 不能同時為1 
  endproperty
  a_no_kernel_data_overlap: assert property (p_no_kernel_data_overlap)
    else $error("SVA: kernel_in and data_in are high simultaneously.");

  initial begin
    clk   = 1'b0;
    rst_n = 1'b0;
    mem_if.init_ports();

    repeat (5) @(posedge clk);
    rst_n = 1'b1;
  end

  initial begin
    uvm_config_db#(virtual axi_lite_if)::set(null, "uvm_test_top.env.agent.*", "vif", axi_if);
    uvm_config_db#(virtual myip_mem_if)::set(null, "uvm_test_top", "mem_vif", mem_if);
    run_test();
  end
endmodule
