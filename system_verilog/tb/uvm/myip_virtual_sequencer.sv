class myip_virtual_sequencer extends uvm_sequencer;
  `uvm_component_utils(myip_virtual_sequencer)

  axi_lite_sequencer axi_seqr;

  // Constructor: creates a virtual sequencer component that can coordinate
  // lower-level sequencers without driving transaction items directly.
  function new(string name = "myip_virtual_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass
