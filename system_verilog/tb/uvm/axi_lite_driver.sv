class axi_lite_driver extends uvm_driver #(axi_lite_item);
  `uvm_component_utils(axi_lite_driver)

  virtual axi_lite_if vif;

  function new(string name = "axi_lite_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF", "virtual interface not found for driver")
    end
  endfunction

  task run_phase(uvm_phase phase);
    axi_lite_item req;
    axi_lite_item rsp;

    vif.init_master_signals();
    wait (vif.ARESETN === 1'b1);

    forever begin
      seq_item_port.get_next_item(req);

      if (req.is_write) begin
        drive_write(req);
      end
      else begin
        drive_read(req);
      end

      rsp = axi_lite_item::type_id::create("rsp");
      rsp.copy(req);
      seq_item_port.item_done(rsp);
    end
  endtask

  task drive_write(ref axi_lite_item tr);
    @(posedge vif.ACLK);
    vif.AWADDR  <= tr.addr;
    vif.AWPROT  <= 3'b000;
    vif.AWVALID <= 1'b1;
    vif.WDATA   <= tr.data;
    vif.WSTRB   <= 4'hF;
    vif.WVALID  <= 1'b1;

    do @(posedge vif.ACLK); while (!(vif.AWREADY && vif.WREADY));

    vif.AWVALID <= 1'b0;
    vif.WVALID  <= 1'b0;
    vif.BREADY  <= 1'b1;

    do @(posedge vif.ACLK); while (!vif.BVALID);
    tr.resp = vif.BRESP;

    @(posedge vif.ACLK);
    vif.BREADY <= 1'b0;
  endtask

  task drive_read(ref axi_lite_item tr);
    @(posedge vif.ACLK);
    vif.ARADDR  <= tr.addr;
    vif.ARPROT  <= 3'b000;
    vif.ARVALID <= 1'b1;

    do @(posedge vif.ACLK); while (!vif.ARREADY);
    vif.ARVALID <= 1'b0;
    vif.RREADY  <= 1'b1;

    do @(posedge vif.ACLK); while (!vif.RVALID);
    tr.rdata = vif.RDATA;
    tr.resp  = vif.RRESP;

    @(posedge vif.ACLK);
    vif.RREADY <= 1'b0;
  endtask
endclass