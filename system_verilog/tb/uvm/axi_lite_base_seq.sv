class axi_lite_base_seq extends uvm_sequence #(axi_lite_item);
  `uvm_object_utils(axi_lite_base_seq)

  function new(string name = "axi_lite_base_seq");
    super.new(name);
  endfunction

  task do_write(bit [3:0] addr, bit [31:0] data, output bit [1:0] resp);
    axi_lite_item req;
    axi_lite_item rsp;

    req = axi_lite_item::type_id::create("wr_req");
    req.is_write = 1;
    req.addr     = addr;
    req.data     = data;

    start_item(req);
    finish_item(req);
    get_response(rsp);
    resp = rsp.resp;
  endtask

  task do_read(bit [3:0] addr, output bit [31:0] rdata, output bit [1:0] resp);
    axi_lite_item req;
    axi_lite_item rsp;

    req = axi_lite_item::type_id::create("rd_req");
    req.is_write = 0;
    req.addr     = addr;

    start_item(req);
    finish_item(req);
    get_response(rsp);
    rdata = rsp.rdata;
    resp  = rsp.resp;
  endtask
endclass