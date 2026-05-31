/*
是最小可跑通測試，目的不是驗證功能正確
，而是確認「環境和基本通道活著」。
*/
class axi_lite_smoke_seq extends axi_lite_base_seq;
  `uvm_object_utils(axi_lite_smoke_seq)

  function new(string name = "axi_lite_smoke_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] rdata;
    bit [1:0]  resp;

    do_write(4'h0, 32'hA5A5_0001, resp);
    do_write(4'h4, 32'h5A5A_0002, resp);
    do_write(4'h8, 32'h1234_5678, resp);
    do_write(4'hC, 32'h8765_4321, resp);

    do_read(4'h0, rdata, resp);
    do_read(4'h4, rdata, resp);
    do_read(4'h8, rdata, resp);
    do_read(4'hC, rdata, resp);
  endtask
endclass