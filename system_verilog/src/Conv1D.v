`timescale 1 ns / 1 ps
module Conv1D( input wire clk, input wire in_st, input wire [2:0]conv_mode, output reg done, output wire signed[36:0] OutData,
				 input wire signed[15:0] a0, input wire signed[15:0] a1,
                 input wire signed[15:0] a2, input wire signed[15:0] a3, input wire signed[15:0] a4, input wire signed[15:0] a5, input wire signed[15:0] a6, 
				 input wire signed[15:0] a7, input wire signed[15:0] a8, input wire signed[15:0] a9, input wire signed[15:0] a10, input wire signed[15:0] a11, 
				 input wire signed[15:0] a12, input wire signed[15:0] a13, input wire signed[15:0] a14, input wire signed[15:0] a15, input wire signed[15:0] a16, 
				 input wire signed[15:0] a17, input wire signed[15:0] a18, input wire signed[15:0] a19, input wire signed[15:0] a20, input wire signed[15:0] a21,
				 input wire signed[15:0] a22, input wire signed[15:0] a23, input wire signed[15:0] a24, input wire signed[15:0] a25, input wire signed[15:0] a26,
                 input wire signed [15:0] Coef0,  input wire signed [15:0] Coef1, input wire signed [15:0] Coef2,  input wire signed [15:0] Coef3,  input wire signed [15:0] Coef4,
				 input wire signed [15:0] Coef5,  input wire signed [15:0] Coef6, input wire signed [15:0] Coef7,  input wire signed [15:0] Coef8,  input wire signed [15:0] Coef9, 
				 input wire signed [15:0] Coef10,  input wire signed [15:0] Coef11, input wire signed [15:0] Coef12,  input wire signed [15:0] Coef13,  input wire signed [15:0] Coef14,
				 input wire signed [15:0] Coef15,  input wire signed [15:0] Coef16, input wire signed [15:0] Coef17,  input wire signed [15:0] Coef18,  input wire signed [15:0] Coef19,
				 input wire signed [15:0] Coef20,  input wire signed [15:0] Coef21, input wire signed [15:0] Coef22,  input wire signed [15:0] Coef23,  input wire signed [15:0] Coef24,
				 input wire signed [15:0] Coef25,  input wire signed [15:0] Coef26 ) ;
//   input wire get_ker, input ena_coef,   input wire [7:0] kernelCoef, output reg getKerDone, 
 
  //reg[7:0] cnt ; 
  (* keep = "true" *) reg signed [31:0] ac0, ac1, ac2, ac3, ac4, ac5, ac6, ac7, ac8, ac9, ac10, ac11, ac12, ac13, ac14, ac15, ac16, ac17, ac18, ac19, ac20, ac21, ac22, ac23, ac24, ac25, ac26 ;
  //wire signed [31:0] out ;


  always@(posedge clk) begin
    if(in_st) begin
        if( conv_mode == 3'b100 ) begin 
            ac26 <= a26 * Coef26 ;
            ac25 <= a25 * Coef25 ;
	        ac24 <= a24 * Coef24 ;
            ac23 <= a23 * Coef23 ;
            ac22 <= a22 * Coef22 ;
            ac21 <= a21 * Coef21 ;
            ac20 <= a20 * Coef20 ;
	        ac19 <= a19 * Coef19 ;
            ac18 <= a18 * Coef18 ;
            ac17 <= a17 * Coef17 ;
            ac16 <= a16 * Coef16 ;
            ac15 <= a15 * Coef15 ;
	        ac14 <= a14 * Coef14 ;
            ac13 <= a13 * Coef13 ;
            ac12 <= a12 * Coef12 ;
            ac11 <= a11 * Coef11 ;
            ac10 <= a10 * Coef10 ;
	        ac9 <= a9 * Coef9 ;
            ac8 <= a8 * Coef8 ;
            ac7 <= a7 * Coef7 ;
            ac6 <= a6 * Coef6 ;
            ac5 <= a5 * Coef5 ;
            ac4 <= a4 * Coef4 ;
            ac3 <= a3 * Coef3 ;
            ac2 <= a2 * Coef2 ;
            ac1 <= a1 * Coef1 ;
            ac0 <= a0 * Coef0 ;
        end
        if( conv_mode == 3'b011 ) begin 
	        ac24 <= a24 * Coef24 ;
            ac23 <= a23 * Coef23 ;
            ac22 <= a22 * Coef22 ;
            ac21 <= a21 * Coef21 ;
            ac20 <= a20 * Coef20 ;
	        ac19 <= a19 * Coef19 ;
            ac18 <= a18 * Coef18 ;
            ac17 <= a17 * Coef17 ;
            ac16 <= a16 * Coef16 ;
            ac15 <= a15 * Coef15 ;
	        ac14 <= a14 * Coef14 ;
            ac13 <= a13 * Coef13 ;
            ac12 <= a12 * Coef12 ;
            ac11 <= a11 * Coef11 ;
            ac10 <= a10 * Coef10 ;
	        ac9 <= a9 * Coef9 ;
            ac8 <= a8 * Coef8 ;
            ac7 <= a7 * Coef7 ;
            ac6 <= a6 * Coef6 ;
            ac5 <= a5 * Coef5 ;
            ac4 <= a4 * Coef4 ;
            ac3 <= a3 * Coef3 ;
            ac2 <= a2 * Coef2 ;
            ac1 <= a1 * Coef1 ;
            ac0 <= a0 * Coef0 ;
        end
        if( conv_mode == 3'b010 ) begin
            ac22 <= a22 * Coef22 ;
            ac21 <= a21 * Coef21 ;
            ac20 <= a20 * Coef20 ;
	        ac19 <= a19 * Coef19 ;
            ac18 <= a18 * Coef18 ;
            ac17 <= a17 * Coef17 ;
            ac16 <= a16 * Coef16 ;
            ac15 <= a15 * Coef15 ;
	        ac14 <= a14 * Coef14 ;
            ac13 <= a13 * Coef13 ;
            ac12 <= a12 * Coef12 ;
            ac11 <= a11 * Coef11 ;
            ac10 <= a10 * Coef10 ;
	        ac9 <= a9 * Coef9 ;
            ac8 <= a8 * Coef8 ;
            ac7 <= a7 * Coef7 ;
            ac6 <= a6 * Coef6 ;
            ac5 <= a5 * Coef5 ;
            ac4 <= a4 * Coef4 ;
            ac3 <= a3 * Coef3 ;
            ac2 <= a2 * Coef2 ;
            ac1 <= a1 * Coef1 ;
            ac0 <= a0 * Coef0 ;
        end 
        if( conv_mode == 3'b001 ) begin 
            ac20 <= a20 * Coef20 ;
	        ac19 <= a19 * Coef19 ;
            ac18 <= a18 * Coef18 ;
            ac17 <= a17 * Coef17 ;
            ac16 <= a16 * Coef16 ;
            ac15 <= a15 * Coef15 ;
	        ac14 <= a14 * Coef14 ;
            ac13 <= a13 * Coef13 ;
            ac12 <= a12 * Coef12 ;
            ac11 <= a11 * Coef11 ;
            ac10 <= a10 * Coef10 ;
	        ac9 <= a9 * Coef9 ;
            ac8 <= a8 * Coef8 ;
            ac7 <= a7 * Coef7 ;
            ac6 <= a6 * Coef6 ;
            ac5 <= a5 * Coef5 ;
            ac4 <= a4 * Coef4 ;
            ac3 <= a3 * Coef3 ;
            ac2 <= a2 * Coef2 ;
            ac1 <= a1 * Coef1 ;
            ac0 <= a0 * Coef0 ;
        end
        done <= 1 ;           
    end
    else begin
        done <= 0 ;
    end
  end 
  
  assign OutData = ( conv_mode == 3'b100 ) ? (ac4 + ac3 + ac2 + ac1 + ac0 + 
				ac5 + ac6 + ac7 + ac8 + ac9 + 
				ac14 + ac13 + ac12 + ac11 + ac10 + 
				ac15 + ac16 + ac17 + ac18 + ac19 + 
				ac24 + ac23 + ac22 + ac21 + ac20 + 
				ac25 + ac26 ) : ( conv_mode == 3'b011 ) ? (ac4 + ac3 + ac2 + ac1 + ac0 + 
				ac5 + ac6 + ac7 + ac8 + ac9 + 
				ac14 + ac13 + ac12 + ac11 + ac10 + 
				ac15 + ac16 + ac17 + ac18 + ac19 + 
				ac24 + ac23 + ac22 + ac21 + ac20 ) : ( conv_mode == 3'b010 ) ? (ac4 + ac3 + ac2 + ac1 + ac0 + 
				ac5 + ac6 + ac7 + ac8 + ac9 + 
				ac14 + ac13 + ac12 + ac11 + ac10 + 
				ac15 + ac16 + ac17 + ac18 + ac19 + 
				ac22 + ac21 + ac20 ) : ( conv_mode == 3'b001 ) ? (ac4 + ac3 + ac2 + ac1 + ac0 + 
				ac5 + ac6 + ac7 + ac8 + ac9 + 
				ac14 + ac13 + ac12 + ac11 + ac10 + 
				ac15 + ac16 + ac17 + ac18 + ac19 + 
				ac20 ) : 0 ; 
/*  
  always@(posedge clk) begin
    if( in_st ) begin 
      OutData <= out ;
      done <= 1 ;
    end
    else begin
      OutData <= OutData ;
      done <= 0 ;
    end
  end
*/  
endmodule