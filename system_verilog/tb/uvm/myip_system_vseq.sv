class myip_system_vseq extends uvm_sequence;
  `uvm_object_utils(myip_system_vseq)
  `uvm_declare_p_sequencer(myip_virtual_sequencer)

  // Constructor: keeps the virtual sequence factory-friendly for scenario
  // replacement or extension from tests.
  function new(string name = "myip_system_vseq");
    super.new(name);
  endfunction

  // Body: runs a basic AXI-Lite smoke stimulus first, then runs the Conv1D
  // system flow on the same AXI sequencer.
  task body();
    axi_lite_smoke_seq smoke_seq;
    myip_conv1d_seq conv1d_seq;

    if (p_sequencer.axi_seqr == null) begin
      `uvm_fatal("VSEQ/NOAXI", "Virtual sequencer has no AXI-Lite sequencer handle")
    end

    `uvm_info("VSEQ", "Starting AXI-Lite smoke sequence", UVM_LOW)
    smoke_seq = axi_lite_smoke_seq::type_id::create("smoke_seq");
    smoke_seq.start(p_sequencer.axi_seqr);

    `uvm_info("VSEQ", "Starting Conv1D system sequence", UVM_LOW)
    conv1d_seq = myip_conv1d_seq::type_id::create("conv1d_seq");
    conv1d_seq.start(p_sequencer.axi_seqr);
  endtask
endclass
