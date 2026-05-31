class axi_lite_cov_subscriber extends uvm_subscriber #(axi_lite_item);
  `uvm_component_utils(axi_lite_cov_subscriber)

  bit       ctrl_rst;
  bit       ctrl_kernel_in;
  bit       ctrl_data_in;
  bit [3:0] ctrl_mode;
  bit       ctrl_op_st;

  covergroup axi_tr_cg with function sample(axi_lite_item tr);
    option.per_instance = 1;

    cp_rw: coverpoint tr.is_write {
      bins read  = {0};
      bins write = {1};
    }

    cp_addr: coverpoint tr.addr {
      bins addr_ctrl        = {4'h0};
      bins addr_done        = {4'h4};
      bins addr_kernel_done = {4'h8};
      bins addr_input_done  = {4'hC};
      bins others           = default;
    }

    cp_resp: coverpoint tr.resp {
      bins okay  = {2'b00};
      bins error = {[2'b01:2'b11]};
    }

    rw_addr_cross: cross cp_rw, cp_addr;
  endgroup

  covergroup ctrl_cg;
    option.per_instance = 1;

    cp_rst: coverpoint ctrl_rst { bins off = {0}; bins on = {1}; }
    cp_kernel_in: coverpoint ctrl_kernel_in { bins off = {0}; bins on = {1}; }
    cp_data_in: coverpoint ctrl_data_in { bins off = {0}; bins on = {1}; }
    cp_op_st: coverpoint ctrl_op_st { bins off = {0}; bins on = {1}; }

    cp_mode: coverpoint ctrl_mode {
      bins mode1 = {4'b0001};
      bins mode2 = {4'b0010};
      bins mode3 = {4'b0100};
      bins mode4 = {4'b1000};
      illegal_bins no_mode = {4'b0000};
      illegal_bins multi_mode = {[4'b0011:4'b1111]};
    }

    mode_op_cross: cross cp_mode, cp_op_st;
    mode_load_cross: cross cp_mode, cp_kernel_in, cp_data_in;
  endgroup

  covergroup status_read_cg with function sample(bit [3:0] addr, bit hit_one);
    option.per_instance = 1;

    cp_status_addr: coverpoint addr {
      bins output_done = {4'h0};
      bins done        = {4'h4};
      bins kernel_done = {4'h8};
      bins input_done  = {4'hC};
    }

    cp_hit_one: coverpoint hit_one {
      bins miss = {0};
      bins hit  = {1};
    }

    status_cross: cross cp_status_addr, cp_hit_one;
  endgroup

  function new(string name = "axi_lite_cov_subscriber", uvm_component parent = null);
    super.new(name, parent);
    axi_tr_cg = new();
    ctrl_cg = new();
    status_read_cg = new();
  endfunction

  function void write(axi_lite_item tr);
    axi_tr_cg.sample(tr);

    if (tr.is_write && tr.addr == 4'h0) begin
      ctrl_rst       = tr.data[0];
      ctrl_kernel_in = tr.data[1];
      ctrl_data_in   = tr.data[2];
      ctrl_mode      = tr.data[6:3];
      ctrl_op_st     = tr.data[7];
      ctrl_cg.sample();
    end

    if (!tr.is_write && (tr.addr inside {4'h0, 4'h4, 4'h8, 4'hC})) begin
      status_read_cg.sample(tr.addr, (tr.rdata != 32'h0));
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV",
      $sformatf("Coverage summary: tr=%0.2f%% ctrl=%0.2f%% status=%0.2f%%",
        axi_tr_cg.get_inst_coverage(),
        ctrl_cg.get_inst_coverage(),
        status_read_cg.get_inst_coverage()),
      UVM_LOW)
  endfunction
endclass

