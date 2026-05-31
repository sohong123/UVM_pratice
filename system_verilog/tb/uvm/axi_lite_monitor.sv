class axi_lite_monitor extends uvm_component;
  `uvm_component_utils(axi_lite_monitor)

  virtual axi_lite_if vif;
  uvm_analysis_port #(axi_lite_item) ap;

  function new(string name = "axi_lite_monitor", uvm_component parent = null);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF", "virtual interface not found for monitor")
    end
  endfunction

  task run_phase(uvm_phase phase);
    bit [3:0] awaddr_q;
    bit [31:0] wdata_q;
    bit [3:0] araddr_q;
    bit have_aw;
    bit have_w;
    bit have_ar;
    axi_lite_item tr;

    have_aw = 0;
    have_w  = 0;
    have_ar = 0;

    wait (vif.ARESETN === 1'b1);

    forever begin
      @(posedge vif.ACLK);

      if (vif.AWVALID && vif.AWREADY) begin
        awaddr_q = vif.AWADDR;
        have_aw  = 1;
      end

      if (vif.WVALID && vif.WREADY) begin
        wdata_q = vif.WDATA;
        have_w  = 1;
      end

      if (vif.BVALID && vif.BREADY && have_aw && have_w) begin
        tr = axi_lite_item::type_id::create("wr_tr");
        tr.is_write = 1;
        tr.addr     = awaddr_q;
        tr.data     = wdata_q;
        tr.resp     = vif.BRESP;
        ap.write(tr);
        have_aw = 0;
        have_w  = 0;
      end

      if (vif.ARVALID && vif.ARREADY) begin
        araddr_q = vif.ARADDR;
        have_ar  = 1;
      end

      if (vif.RVALID && vif.RREADY && have_ar) begin
        tr = axi_lite_item::type_id::create("rd_tr");
        tr.is_write = 0;
        tr.addr     = araddr_q;
        tr.rdata    = vif.RDATA;
        tr.resp     = vif.RRESP;
        ap.write(tr);
        have_ar = 0;
      end
    end
  endtask
endclass