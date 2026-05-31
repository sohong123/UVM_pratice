`timescale 1ns / 1ps

module Input_sft_reg( input wire clk, input wire in_st, input wire [2:0]conv_mode, input wire signed[15:0] inputData,
                      output wire signed[15:0] outputData0, output wire signed[15:0] outputData1, output wire signed[15:0] outputData2, output wire signed[15:0] outputData3, 
					  output wire signed[15:0] outputData4, output wire signed[15:0] outputData5, output wire signed[15:0] outputData6, output wire signed[15:0] outputData7,
                      output wire signed[15:0] outputData8, output wire signed[15:0] outputData9, output wire signed[15:0] outputData10, output wire signed[15:0] outputData11, 
					  output wire signed[15:0] outputData12, output wire signed[15:0] outputData13, output wire signed[15:0] outputData14, output wire signed[15:0] outputData15, 
					  output wire signed[15:0] outputData16, output wire signed[15:0] outputData17, output wire signed[15:0] outputData18, output wire signed[15:0] outputData19,
					  output wire signed[15:0] outputData20, output wire signed[15:0] outputData21, output wire signed[15:0] outputData22, output wire signed[15:0] outputData23,
					  output wire signed[15:0] outputData24, output wire signed[15:0] outputData25, output wire signed[15:0] outputData26 );
  
  reg signed [15:0]  a0, a1, a2, a3, a4 ;
  reg signed [15:0]  a5, a6, a7, a8, a9 ;
  reg signed [15:0]  a10, a11, a12, a13, a14 ;
  reg signed [15:0]  a15, a16, a17, a18, a19 ;
  reg signed [15:0]  a20, a21, a22, a23, a24 ;
  reg signed [15:0]  a25, a26 ;
  
  always@(posedge clk) begin
    if(in_st) begin
        if( conv_mode == 3'b100 ) begin
            a26 <= inputData ;
            a25 <= a26 ;
            a24 <= a25 ;
            a23 <= a24 ;
            a22 <= a23 ;
            a21 <= a22 ; 
            a20 <= a21 ;
	        a19 <= a20 ;
	        a18 <= a19 ;
	        a17 <= a18 ;
	        a16 <= a17 ;
	        a15 <= a16 ;
	        a14 <= a15 ;
	        a13 <= a14 ;
	        a12 <= a13 ;
	        a11 <= a12 ;
	        a10 <= a11 ;
	        a9 <= a10 ;
	        a8 <= a9 ;
	        a7 <= a8 ;
	        a6 <= a7 ;
	        a5 <= a6 ;
	        a4 <= a5 ;
	        a3 <= a4 ;
	        a2 <= a3 ;
	        a1 <= a2 ;
	        a0 <= a1 ;
        end
        if( conv_mode == 3'b011 ) begin
            a24 <= inputData ;
            a23 <= a24 ;
            a22 <= a23 ;
            a21 <= a22 ; 
            a20 <= a21 ;
	        a19 <= a20 ;
	        a18 <= a19 ;
	        a17 <= a18 ;
	        a16 <= a17 ;
	        a15 <= a16 ;
	        a14 <= a15 ;
	        a13 <= a14 ;
	        a12 <= a13 ;
	        a11 <= a12 ;
	        a10 <= a11 ;
	        a9 <= a10 ;
	        a8 <= a9 ;
	        a7 <= a8 ;
	        a6 <= a7 ;
	        a5 <= a6 ;
	        a4 <= a5 ;
	        a3 <= a4 ;
	        a2 <= a3 ;
	        a1 <= a2 ;
	        a0 <= a1 ;
        end
        if( conv_mode == 3'b010 ) begin
            a22 <= inputData ;
            a21 <= a22 ; 
            a20 <= a21 ;
	        a19 <= a20 ;
	        a18 <= a19 ;
	        a17 <= a18 ;
	        a16 <= a17 ;
	        a15 <= a16 ;
	        a14 <= a15 ;
	        a13 <= a14 ;
	        a12 <= a13 ;
	        a11 <= a12 ;
	        a10 <= a11 ;
	        a9 <= a10 ;
	        a8 <= a9 ;
	        a7 <= a8 ;
	        a6 <= a7 ;
	        a5 <= a6 ;
	        a4 <= a5 ;
	        a3 <= a4 ;
	        a2 <= a3 ;
	        a1 <= a2 ;
	        a0 <= a1 ;
        end
        if( conv_mode == 3'b001 ) begin 
            a20 <= inputData ;
	        a19 <= a20 ;
	        a18 <= a19 ;
	        a17 <= a18 ;
	        a16 <= a17 ;
	        a15 <= a16 ;
	        a14 <= a15 ;
	        a13 <= a14 ;
	        a12 <= a13 ;
	        a11 <= a12 ;
	        a10 <= a11 ;
	        a9 <= a10 ;
	        a8 <= a9 ;
	        a7 <= a8 ;
	        a6 <= a7 ;
	        a5 <= a6 ;
	        a4 <= a5 ;
	        a3 <= a4 ;
	        a2 <= a3 ;
	        a1 <= a2 ;
	        a0 <= a1 ;
        end
     end            
  end 
  
  assign outputData0 = a0 ;
  assign outputData1 = a1 ;
  assign outputData2 = a2 ;    
  assign outputData3 = a3 ;
  assign outputData4 = a4 ; 
   
  assign outputData5 = a5 ;
  assign outputData6 = a6 ;
  assign outputData7 = a7 ;    
  assign outputData8 = a8 ;
  assign outputData9 = a9 ;
  
  assign outputData10 = a10 ;
  assign outputData11 = a11 ;
  assign outputData12 = a12 ;    
  assign outputData13 = a13 ;
  assign outputData14 = a14 ;       
  
  assign outputData15 = a15 ;
  assign outputData16 = a16 ;
  assign outputData17 = a17 ;    
  assign outputData18 = a18 ;
  assign outputData19 = a19 ;   
   
  assign outputData20 = a20 ;
  assign outputData21 = a21 ;
  assign outputData22 = a22 ;
  assign outputData23 = a23 ;
  assign outputData24 = a24 ;
  assign outputData25 = a25 ;
  assign outputData26 = a26 ; 
     
endmodule
