class axi_lite_env extends uvm_env;
  `uvm_component_utils(axi_lite_env)

  axi_lite_agent      agent;
  axi_lite_scoreboard sb;
  axi_lite_cov_subscriber cov;
  myip_virtual_sequencer vseqr;

  // Constructor: creates the UVM environment shell.
  function new(string name = "axi_lite_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase: creates the AXI agent, shared virtual sequencer, scoreboard,
  // and coverage subscriber.
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent = axi_lite_agent::type_id::create("agent", this);
    vseqr = myip_virtual_sequencer::type_id::create("vseqr", this);
    sb    = axi_lite_scoreboard::type_id::create("sb", this);
    cov   = axi_lite_cov_subscriber::type_id::create("cov", this);
  endfunction

  // Connect phase: wires analysis subscribers and gives the virtual sequencer
  // access to the concrete AXI-Lite sequencer.
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    vseqr.axi_seqr = agent.seqr;
    agent.mon.ap.connect(sb.analysis_export);
    agent.mon.ap.connect(cov.analysis_export);
  endfunction
endclass
