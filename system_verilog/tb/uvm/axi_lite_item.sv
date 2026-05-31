class axi_lite_item extends uvm_sequence_item;
  rand bit                  is_write;
  rand bit [3:0]            addr;
  rand bit [31:0]           data;
       bit [31:0]           rdata;
       bit [1:0]            resp;

  `uvm_object_utils_begin(axi_lite_item)
    `uvm_field_int(is_write, UVM_ALL_ON)
    `uvm_field_int(addr,     UVM_ALL_ON)
    `uvm_field_int(data,     UVM_ALL_ON)
    `uvm_field_int(rdata,    UVM_ALL_ON)
    `uvm_field_int(resp,     UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "axi_lite_item");
    super.new(name);
  endfunction
endclass

