/*
是最小可跑通測試，目的不是驗證功能正確
，而是確認「環境和基本通道活著」。
*/
class axi_lite_smoke_test extends axi_lite_base_test;
  `uvm_component_utils(axi_lite_smoke_test)

  function new(string name = "axi_lite_smoke_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    axi_lite_smoke_seq seq;

    phase.raise_objection(this);
    seq = axi_lite_smoke_seq::type_id::create("seq");
    seq.start(env.agent.seqr);
    phase.drop_objection(this);
  endtask
endclass