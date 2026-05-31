interface myip_mem_if(input logic clk);
  logic [15:0] addra0;
  logic        clka0;
  logic [31:0] dina0;
  logic [31:0] douta0;
  logic        ena0;
  logic        wea0;

  logic [15:0] addra1;
  logic        clka1;
  logic [31:0] dina1;
  logic [31:0] douta1;
  logic        ena1;
  logic        wea1;

  logic [31:0] addra2;
  logic        clka2;
  logic [31:0] dina2;
  logic [31:0] douta2;
  logic        ena2;
  logic        wea2;

  logic        saw_shift_start;
  logic        saw_conv_done;
  logic        saw_out_nonzero;
  logic        saw_alldone;

  task automatic init_ports();
    addra0 = '0; dina0 = '0; ena0 = 1'b0; wea0 = 1'b0; clka0 = 1'b0;
    addra1 = '0; dina1 = '0; ena1 = 1'b0; wea1 = 1'b0; clka1 = 1'b0;
    addra2 = '0; dina2 = '0; ena2 = 1'b0; wea2 = 1'b0; clka2 = 1'b0;
    saw_shift_start = 1'b0;
    saw_conv_done   = 1'b0;
    saw_out_nonzero = 1'b0;
    saw_alldone     = 1'b0;
  endtask

  task automatic write_input_word(input int unsigned word_idx, input logic [31:0] data);
    @(posedge clk);
    addra0 <= word_idx[15:0] << 2;
    dina0  <= data;
    ena0   <= 1'b1;
    wea0   <= 1'b1;
    @(posedge clk);
    ena0   <= 1'b0;
    wea0   <= 1'b0;
  endtask

  task automatic write_kernel_word(input int unsigned word_idx, input logic [31:0] data);
    @(posedge clk);
    addra2 <= word_idx[31:0] << 2;
    dina2  <= data;
    ena2   <= 1'b1;
    wea2   <= 1'b1;
    @(posedge clk);
    ena2   <= 1'b0;
    wea2   <= 1'b0;
  endtask

  task automatic read_output_word(input int unsigned word_idx, output logic [31:0] data);
    @(posedge clk);
    addra1 <= word_idx[15:0] << 2;
    ena1   <= 1'b1;
    wea1   <= 1'b0;
    @(posedge clk);
    data = douta1;
    ena1 <= 1'b0;
  endtask
endinterface

