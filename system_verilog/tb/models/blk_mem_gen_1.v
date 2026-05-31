module blk_mem_gen_1 (
  input  wire        clka,
  input  wire        ena,
  input  wire [0:0]  wea,
  input  wire [10:0] addra,
  input  wire [31:0] dina,
  output reg  [31:0] douta
);
  reg [31:0] mem [0:2047];

  always @(posedge clka) begin
    if (ena) begin
      if (wea[0]) begin
        mem[addra] <= dina;
      end
      douta <= mem[addra];
    end
  end
endmodule