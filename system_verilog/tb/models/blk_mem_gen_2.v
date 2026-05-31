module blk_mem_gen_2 (
  input  wire        clka,
  input  wire        ena,
  input  wire [0:0]  wea,
  input  wire [15:0] addra,
  input  wire [15:0] dina,
  output reg  [15:0] douta
);
  reg [15:0] mem [0:65535];

  always @(posedge clka) begin
    if (ena) begin
      if (wea[0]) begin
        mem[addra] <= dina;
      end
      douta <= mem[addra];
    end
  end
endmodule