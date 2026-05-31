class myip_conv1d_test extends axi_lite_base_test;
  `uvm_component_utils(myip_conv1d_test)

  // Constructor: keeps the test factory-friendly and gives reports a stable
  // component name.
  function new(string name = "myip_conv1d_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase: enables the Conv1D DPI numeric checker only for this system
  // datapath test, leaving AXI-only smoke tests lightweight.
  function void build_phase(uvm_phase phase);
    uvm_config_db#(bit)::set(this, "env.sb", "enable_dpi_compare", 1'b1);
    super.build_phase(phase);
  endfunction

  // Run phase: launches the virtual system scenario. The virtual sequence
  // first performs AXI smoke traffic, then starts the Conv1D datapath flow.
  task run_phase(uvm_phase phase);
    myip_system_vseq vseq;

    phase.raise_objection(this);
    vseq = myip_system_vseq::type_id::create("vseq");
    vseq.start(env.vseqr);
    phase.drop_objection(this);
  endtask
endclass
