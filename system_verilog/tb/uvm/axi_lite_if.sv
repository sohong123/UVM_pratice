interface axi_lite_if #(parameter int ADDR_WIDTH = 4, DATA_WIDTH = 32) (
  input logic ACLK,
  input logic ARESETN
);
  logic [ADDR_WIDTH-1:0] AWADDR;
  logic [2:0]            AWPROT;
  logic                  AWVALID;
  logic                  AWREADY;
  logic [DATA_WIDTH-1:0] WDATA;
  logic [(DATA_WIDTH/8)-1:0] WSTRB;
  logic                  WVALID;
  logic                  WREADY;
  logic [1:0]            BRESP;
  logic                  BVALID;
  logic                  BREADY;
  logic [ADDR_WIDTH-1:0] ARADDR;
  logic [2:0]            ARPROT;
  logic                  ARVALID;
  logic                  ARREADY;
  logic [DATA_WIDTH-1:0] RDATA;
  logic [1:0]            RRESP;
  logic                  RVALID;
  logic                  RREADY;

  task automatic init_master_signals();
    AWADDR  = '0;
    AWPROT  = '0;
    AWVALID = 1'b0;
    WDATA   = '0;
    WSTRB   = '0;
    WVALID  = 1'b0;
    BREADY  = 1'b0;
    ARADDR  = '0;
    ARPROT  = '0;
    ARVALID = 1'b0;
    RREADY  = 1'b0;
  endtask
endinterface

