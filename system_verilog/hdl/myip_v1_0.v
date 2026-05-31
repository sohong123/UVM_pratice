
`timescale 1 ns / 1 ps

	module myip_v1_0 #
	(
		// Users to add parameters here

		// User parameters ends
		// Do not modify the parameters beyond this line


		// Parameters of Axi Slave Bus Interface S00_AXI
		parameter integer C_S00_AXI_DATA_WIDTH	= 32,
		parameter integer C_S00_AXI_ADDR_WIDTH	= 4
	)
	(
		// Users to add ports here
        //bram0
        input wire [15:0] addra0,
        input wire clka0,
        input wire [31:0] dina0,    // we do fixpoint, so real lenght is 16bits
        output wire [31:0] douta0,  // we do fixpoint, so real lenght is 16bits
        input wire ena0,
        input wire wea0,    // bram0 for input 1D
        
        //bram1
        input wire [15:0] addra1,
        input wire clka1,
        input wire [31:0] dina1,
        output wire [31:0] douta1,
        input wire ena1,
        input wire wea1,   // bram1 for output 
        
        //bram2
        input wire [31:0] addra2, //  this version use 42 ,   
        input wire clka2,
        input wire [31:0] dina2,  // we do fixpoint, so real lenght is 16bits
        output wire [31:0] douta2, // we do fixpoint, so real lenght is 16bits
        input wire ena2,
        input wire wea2,   // bram1 for kernel 
		// User ports ends
		// Do not modify the ports beyond this line

		// Ports of Axi Slave Bus Interface S00_AXI
		input wire  s00_axi_aclk,
		input wire  s00_axi_aresetn,
		input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
		input wire [2 : 0] s00_axi_awprot,
		input wire  s00_axi_awvalid,
		output wire  s00_axi_awready,
		input wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
		input wire [(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
		input wire  s00_axi_wvalid,
		output wire  s00_axi_wready,
		output wire [1 : 0] s00_axi_bresp,
		output wire  s00_axi_bvalid,
		input wire  s00_axi_bready,
		input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
		input wire [2 : 0] s00_axi_arprot,
		input wire  s00_axi_arvalid,
		output wire  s00_axi_arready,
		output wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
		output wire [1 : 0] s00_axi_rresp,
		output wire  s00_axi_rvalid,
		input wire  s00_axi_rready
	);
// Instantiation of Axi Bus Interface S00_AXI
	myip_v1_0_S00_AXI # ( 
		.C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
		.C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
	) myip_v1_0_S00_AXI_inst (
	    .done(alldone),
	    .kernel_done(kernel_done),
	    .input_done(input_done),
	    .output_done(output_done),
	    .rst(rst),
	    .data_in(data_in),
	    .kernel_in(kernel_in),
	    .mode1(mode1),
	    .mode2(mode2),
	    .mode3(mode3),
	    .mode4(mode4),
	    .op_st(op_st),
		.S_AXI_ACLK(s00_axi_aclk),
		.S_AXI_ARESETN(s00_axi_aresetn),
		.S_AXI_AWADDR(s00_axi_awaddr),
		.S_AXI_AWPROT(s00_axi_awprot),
		.S_AXI_AWVALID(s00_axi_awvalid),
		.S_AXI_AWREADY(s00_axi_awready),
		.S_AXI_WDATA(s00_axi_wdata),
		.S_AXI_WSTRB(s00_axi_wstrb),
		.S_AXI_WVALID(s00_axi_wvalid),
		.S_AXI_WREADY(s00_axi_wready),
		.S_AXI_BRESP(s00_axi_bresp),
		.S_AXI_BVALID(s00_axi_bvalid),
		.S_AXI_BREADY(s00_axi_bready),
		.S_AXI_ARADDR(s00_axi_araddr),
		.S_AXI_ARPROT(s00_axi_arprot),
		.S_AXI_ARVALID(s00_axi_arvalid),
		.S_AXI_ARREADY(s00_axi_arready),
		.S_AXI_RDATA(s00_axi_rdata),
		.S_AXI_RRESP(s00_axi_rresp),
		.S_AXI_RVALID(s00_axi_rvalid),
		.S_AXI_RREADY(s00_axi_rready)
	);

	// Add user logic here
	(* keep = "true" *) wire alldone, rst, data_in, kernel_in, mode1, mode2, mode3, mode4, op_st, kernel_done, input_done, output_done ;
	(* keep = "true" *) reg signed [15:0] coef_buf[26:0] ;  // Biggest kernel weight  has 27
	(* keep = "true" *) wire signed[15:0] oneD[26:0] ;     // Biggest input1D has 27
	(* keep = "true" *) reg signed [36:0] tempData[127:0] ;  // Biggest kernel weight  has 27
	(* keep = "true" *) reg[8:0] cnt ;
	(* keep = "true" *) reg[15:0] all_cnt ;
	(* keep = "true" *) reg[8:0] done_cnt ;
	(* keep = "true" *) reg[8:0] done_cntd ;
	(* keep = "true" *) reg[8:0] channel_cnt ;
	reg[15:0] kernel_cnt ;  // max depth is 64*32*27 = 55296
	reg[5:0] kernel_addr_cnt ;
	reg[5:0] coebuff_addr_cnt ;
	reg[10:0] data_cnt ;   // max depth is 32*58 = 1856
	reg[15:0] out_cnt ;  //  
	(* keep = "true" *) reg[10:0] convdone_cnt ;   // use for count about finish how many times conv, if layer1 shoud complete 4 tmes
    (* keep = "true" *) wire signed [36:0] OutData ;
	(* keep = "true" *) reg conv_op_st ;
	integer i ;
	reg op_st_d ;
	reg done_d ;
	reg shf_op_st ;
	wire done ;
	wire convdone ;
	reg convdone_d ;
	reg alldone_keep ;
    wire bram_wea0, bram_ena0, bram_wea1, bram_ena1, bram_wea2, bram_ena2 ;
    wire signed [15:0] bram_dina0, bram_douta0, bram_dina2, bram_douta2 ;
    wire signed [31:0] bram_dina1, bram_douta1 ;
    wire[11:0] bram_addra0 ;    // [15:0] 1856
    wire[11:0] bram_addra1 ;  // [15:0] 2048  0-2047
    wire[15:0] bram_addra2 ;  // 55296
    reg[2:0] conv_mode ;   //  4 layer use 2 bit to control which layer ;
    
    assign bram_addra0 = data_in ? addra0 >> 2 : (op_st && !alldone_keep) ? 
                        ((conv_mode == 3'b100) ? (cnt + (convdone_cnt * 58)) :
                        (conv_mode == 3'b011) ? (cnt + (convdone_cnt * 88)) :
                        (conv_mode == 3'b010) ? (cnt + (convdone_cnt * 150)) : 
                        (conv_mode == 3'b001) ? cnt : 0)
                        : 0 ;
    assign bram_ena0 = data_in ? ena0 : (op_st && !alldone_keep) ? 1 : 0 ;
    assign bram_wea0 = data_in ? wea0 : 0 ;
    assign bram_dina0 = data_in ? dina0 : 0 ;
    
    assign bram_addra2 = kernel_in ? addra2 >> 2 : (op_st && !alldone_keep) ?
                         ((conv_mode == 3'b100) ? (kernel_addr_cnt + (convdone_cnt * 27) + (channel_cnt * 864)) :
                         (conv_mode == 3'b011) ? (kernel_addr_cnt + (convdone_cnt * 25) + (channel_cnt * 400)) :
                         (conv_mode == 3'b010) ? (kernel_addr_cnt + (convdone_cnt * 23) + (channel_cnt * 92)) : 
                         (conv_mode == 3'b001) ? (kernel_addr_cnt + (convdone_cnt * 21)) : 0)
                         : 0 ;    //  use datain may cause error ;
    assign bram_ena2 = kernel_in ? ena2 : (op_st && !alldone_keep) ? 1 : 0 ;            //  use datain may cause error ; 
    assign bram_wea2 = kernel_in ? wea2 : 0 ;
    assign bram_dina2 = kernel_in ? dina2 : 0 ;
    
    always@(posedge s00_axi_aclk) begin
        if( mode4 == 1'b1 ) conv_mode <= 3'b100 ;
        else if( mode3 == 1'b1 ) conv_mode <= 3'b011 ; 
        else if( mode2 == 1'b1 ) conv_mode <= 3'b010 ;
        else if( mode1 == 1'b1 ) conv_mode <= 3'b001 ;
        else conv_mode <= conv_mode ;
    end    
    
    always@(posedge s00_axi_aclk) begin
        if(rst) kernel_cnt <= 0 ;
        else if(ena2) begin
            if( mode4 == 1'b1 )
                if(kernel_cnt == 55295 )  // 64*32*27 = 55296
                    kernel_cnt <= kernel_cnt ;
                else kernel_cnt <= kernel_cnt + 1 ;            
            else if( mode3 == 1'b1 ) 
                if(kernel_cnt == 12799 ) // 32*16*25 = 12800 
                    kernel_cnt <= kernel_cnt ;
                else kernel_cnt <= kernel_cnt + 1 ;    
            else if( mode2 == 1'b1 ) 
                if(kernel_cnt == 1471 ) // 16*4*23 = 1472
                    kernel_cnt <= kernel_cnt ;
                else kernel_cnt <= kernel_cnt + 1 ;
            else if( mode1 == 1'b1 ) 
                if(kernel_cnt == 83 ) // 4*21 = 84  
                    kernel_cnt <= kernel_cnt ;
                else kernel_cnt <= kernel_cnt + 1 ;
            else     
                kernel_cnt <= kernel_cnt + 1 ;    // data_in & mode will come together, so use conv_mode (from upper block it will delay 1 colck) to let kernel_cnt start .
        end    
        else kernel_cnt <= kernel_cnt ;
    end
    
    assign kernel_done = ((conv_mode == 3'b100) && (kernel_cnt == 55295)) ? 1 : ((conv_mode == 3'b011) && (kernel_cnt == 12799)) ? 1 :  // 
                        ((conv_mode == 3'b010) && (kernel_cnt == 1471)) ? 1 : ((conv_mode == 3'b001) && (kernel_cnt == 83)) ? 1 : 0 ;
    
    always@(posedge s00_axi_aclk) begin
        if(rst) data_cnt <= 0 ;
        else if(ena0) begin
            if( mode4 == 1'b1 )
                if(data_cnt == 1855 )  // 32*58 = 1856
                    data_cnt <= data_cnt ;
                else data_cnt <= data_cnt + 1 ;            
            else if( mode3 == 1'b1 ) 
                if(data_cnt == 1407 ) // 16*88 = 1408 
                    data_cnt <= data_cnt ;
                else data_cnt <= data_cnt + 1 ;    
            else if( mode2 == 1'b1 ) 
                if(data_cnt == 599 ) // 4*150 = 600
                    data_cnt <= data_cnt ;
                else data_cnt <= data_cnt + 1 ;
            else if( mode1 == 1'b1 ) 
                if(data_cnt == 275 ) // first layer input is 276   
                    data_cnt <= data_cnt ;
                else data_cnt <= data_cnt + 1 ;
            else     
                data_cnt <= data_cnt + 1 ;    // data_in & mode will come together, so use conv_mode (from upper block it will delay 1 colck) to let data_cnt start .
        end    
        else data_cnt <= data_cnt ;
    end
    
    assign input_done = ((conv_mode == 3'b100) && (data_cnt == 1855)) ? 1 : ((conv_mode == 3'b011) && (data_cnt == 1407)) ? 1 : 
                        ((conv_mode == 3'b010) && (data_cnt == 599)) ? 1 : ((conv_mode == 3'b001) && (data_cnt == 275)) ? 1 : 0 ;

    always@(posedge s00_axi_aclk) begin
        if(rst) out_cnt <= 0 ;
        else if(ena1) begin
            if( mode4 == 1'b1 )
                if(out_cnt == 31 )  // 32*58 = 1856
                    out_cnt <= out_cnt ;
                else out_cnt <= out_cnt + 1 ;            
            else if( mode3 == 1'b1 ) 
                if(out_cnt == 63 )  
                    out_cnt <= out_cnt ;
                else out_cnt <= out_cnt + 1 ;    
            else if( mode2 == 1'b1 ) 
                if(out_cnt == 127 ) 
                    out_cnt <= out_cnt ;
                else out_cnt <= out_cnt + 1 ;
            else if( mode1 == 1'b1 ) 
                if(out_cnt == 1023 )  
                    out_cnt <= out_cnt ;
                else out_cnt <= out_cnt + 1 ;
            else     
                out_cnt <= out_cnt + 1 ;    // data_in & mode will come together, so use conv_mode (from upper block it will delay 1 colck) to let data_cnt start .
        end    
        else out_cnt <= out_cnt ;
    end
    
    assign output_done = ((conv_mode == 3'b100) && (out_cnt == 31)) ? 1 : ((conv_mode == 3'b011) && (out_cnt == 63)) ? 1 : 
                        ((conv_mode == 3'b010) && (out_cnt == 127)) ? 1 : ((conv_mode == 3'b001) && (out_cnt == 1023)) ? 1 : 0 ;
    
    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) begin
            op_st_d <= 0 ; 
        end
        else if( (op_st && !alldone_keep) ) 
            op_st_d <= 1 ;
        else
            op_st_d <= op_st_d ;    
    end    
    
    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) begin
            kernel_addr_cnt <= 0 ;
        end
        else if( (op_st && !alldone_keep) ) begin
            if( mode4 && kernel_addr_cnt < 26 )
                kernel_addr_cnt <= kernel_addr_cnt + 1 ;
            else if( mode3 && kernel_addr_cnt < 24 )
                kernel_addr_cnt <= kernel_addr_cnt + 1 ; 
            else if( mode2 && kernel_addr_cnt < 22 )
                kernel_addr_cnt <= kernel_addr_cnt + 1 ;
            else if( mode1 && kernel_addr_cnt < 20 )
                kernel_addr_cnt <= kernel_addr_cnt + 1 ;
            else
                kernel_addr_cnt <= kernel_addr_cnt ; 
        end
        else
            kernel_addr_cnt <= kernel_addr_cnt ;
    end
    
    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) begin
            coebuff_addr_cnt <= 0 ;
        end
        else if( op_st_d ) begin
            if( mode4 && coebuff_addr_cnt < 26 )
                coebuff_addr_cnt <= coebuff_addr_cnt + 1 ;
            else if( mode3 && coebuff_addr_cnt < 24 )
                coebuff_addr_cnt <= coebuff_addr_cnt + 1 ; 
            else if( mode2 && coebuff_addr_cnt < 22 )
                coebuff_addr_cnt <= coebuff_addr_cnt + 1 ;
            else if( mode1 && coebuff_addr_cnt < 20 )
                coebuff_addr_cnt <= coebuff_addr_cnt + 1 ;
            else
                coebuff_addr_cnt <= coebuff_addr_cnt ; 
        end
        else
            coebuff_addr_cnt <= coebuff_addr_cnt ;
    end    
    
    always@(posedge s00_axi_aclk) begin
        if( op_st_d ) begin
            coef_buf[coebuff_addr_cnt] <= bram_douta2 ;  //  
        end
    end
        
    blk_mem_gen_2 bram2(.clka(s00_axi_aclk), .addra(bram_addra2), .dina(bram_dina2), .douta(bram_douta2), .wea(bram_wea2), .ena(bram_ena2)) ;   //  ?? kernel coef
    blk_mem_gen_0 bram0(.clka(s00_axi_aclk), .addra(bram_addra0), .dina(bram_dina0), .douta(bram_douta0), .wea(bram_wea0), .ena(bram_ena0)) ;   //  ?? input 

    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) cnt <= 0 ;
        // else if(cnt == 275) cnt <= cnt ; 
        else if((op_st && !alldone_keep)) begin
            if(conv_mode == 3'b100 ) begin
                if(cnt == 57) cnt <= cnt ;
                else cnt <= cnt + 1 ;
            end                
            else if(conv_mode == 3'b011 ) begin
                if(cnt == 87) cnt <= cnt ;
                else cnt <= cnt + 1 ;
            end        
            else if(conv_mode == 3'b010 ) begin 
                if(cnt == 149) cnt <= cnt ;
                else cnt <= cnt + 1 ;
            end    
            else if(conv_mode == 3'b001 ) begin
                if(cnt == 275) cnt <= cnt ;  //  ( 21 + 276 ) *4 = 1188
                else cnt <= cnt + 1 ;
            end     
            else         
                cnt <= cnt + 1 ;
        end        
        else cnt <= cnt ;
    end
    
    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) shf_op_st <= 0 ;
        else if((op_st && !alldone_keep)) shf_op_st <= 1 ;
        else shf_op_st <= 0 ;
    end
    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////  2023/04/12  done_cnt all add 1
    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) conv_op_st <= 0 ;
        else if( conv_mode == 3'b100 ) begin
            if(cnt >= 27 && done_cnt < 30 ) conv_op_st <= 1 ;
            else conv_op_st <= 0 ;
        end
        else if( conv_mode == 3'b011 ) begin
            if(cnt >= 25 && done_cnt < 62 ) conv_op_st <= 1 ;
            else conv_op_st <= 0 ;
        end
        else if( conv_mode == 3'b010 ) begin
            if(cnt >= 23 && done_cnt < 126 ) conv_op_st <= 1 ;
            else conv_op_st <= 0 ;
        end
        else if( conv_mode == 3'b001 ) begin
            if(cnt >= 21 && done_cnt < 254 ) conv_op_st <= 1 ;
            else conv_op_st <= 0 ;
        end
        // else if(cnt >= 21 && done_cnt < 254 ) conv_op_st <= 1 ;   
        else  conv_op_st <= 0 ;
    end
                           
    Input_sft_reg U_sft( .clk(s00_axi_aclk), .in_st(shf_op_st), .conv_mode(conv_mode), .inputData(bram_douta0),
                         .outputData0(oneD[0]), .outputData1(oneD[1]), .outputData2(oneD[2]), .outputData3(oneD[3]), 
		 	             .outputData4(oneD[4]), .outputData5(oneD[5]), .outputData6(oneD[6]), .outputData7(oneD[7]),
                         .outputData8(oneD[8]), .outputData9(oneD[9]), .outputData10(oneD[10]), .outputData11(oneD[11]), 
				         .outputData12(oneD[12]), .outputData13(oneD[13]), .outputData14(oneD[14]), .outputData15(oneD[15]), 
				         .outputData16(oneD[16]), .outputData17(oneD[17]), .outputData18(oneD[18]), .outputData19(oneD[19]),
                         .outputData20(oneD[20]), .outputData21(oneD[21]), .outputData22(oneD[22]), .outputData23(oneD[23]),
                         .outputData24(oneD[24]), .outputData25(oneD[25]), .outputData26(oneD[26]) ) ;

                             
   
    Conv1D U_1D( .clk(s00_axi_aclk), .in_st(conv_op_st), .conv_mode(conv_mode), .done(done), .OutData(OutData),
				 .a0(oneD[0]), .a1(oneD[1]), .a2(oneD[2]), .a3(oneD[3]), .a4(oneD[4]), .a5(oneD[5]), .a6(oneD[6]), .a7(oneD[7]), .a8(oneD[8]), .a9(oneD[9]), .a10(oneD[10]), 
				 .a11(oneD[11]), .a12(oneD[12]), .a13(oneD[13]), .a14(oneD[14]), .a15(oneD[15]), .a16(oneD[16]), .a17(oneD[17]), .a18(oneD[18]), .a19(oneD[19]), .a20(oneD[20]),
				 .a21(oneD[21]), .a22(oneD[22]), .a23(oneD[23]), .a24(oneD[24]), .a25(oneD[25]), .a26(oneD[26]),
                 .Coef0(coef_buf[0]), .Coef1(coef_buf[1]), .Coef2(coef_buf[2]), .Coef3(coef_buf[3]), .Coef4(coef_buf[4]), .Coef5(coef_buf[5]), .Coef6(coef_buf[6]),
                 .Coef7(coef_buf[7]), .Coef8(coef_buf[8]), .Coef9(coef_buf[9]), .Coef10(coef_buf[10]), .Coef11(coef_buf[11]), .Coef12(coef_buf[12]), .Coef13(coef_buf[13]),
                 .Coef14(coef_buf[14]), .Coef15(coef_buf[15]), .Coef16(coef_buf[16]), .Coef17(coef_buf[17]), .Coef18(coef_buf[18]), .Coef19(coef_buf[19]), .Coef20(coef_buf[20]),
                 .Coef21(coef_buf[21]), .Coef22(coef_buf[22]), .Coef23(coef_buf[23]), .Coef24(coef_buf[24]), .Coef25(coef_buf[25]), .Coef26(coef_buf[26]) );
    
    always@(posedge s00_axi_aclk) begin
      if(rst || convdone_d) begin
          done_d <= 0 ;
      end
      else if(done && !mode1 ) begin
          done_d <= 1 ;  // 
      end
      else
          done_d <= 0 ;
    end

    always@(posedge s00_axi_aclk) begin
        if(rst || convdone_d) done_cntd <= 0 ;
        //else if(done_cnt == 255) done_cnt <= done_cnt ; 
        else if( conv_mode == 3'b100 && done_d ) begin
            if(done_cntd == 31) done_cntd <= done_cntd ;
            else done_cntd <= done_cntd + 1 ;
        end
        else if( conv_mode == 3'b011 && done_d ) begin
            if(done_cntd == 63) done_cntd <= done_cntd ;
            else done_cntd <= done_cntd + 1 ;
        end
        else if( conv_mode == 3'b010 && done_d ) begin
            if(done_cntd == 127) done_cntd <= done_cntd ;
            else done_cntd <= done_cntd + 1 ;
        end
        else if( conv_mode == 3'b001 && done_d ) begin
            if(done_cntd == 255) done_cntd <= done_cntd ;
            else done_cntd <= done_cntd + 1 ;
        end    
        else  done_cntd <= done_cntd ;
    end
    
    always@(posedge s00_axi_aclk) begin
        if(rst || convdone) done_cnt <= 0 ;
        //else if(done_cnt == 255) done_cnt <= done_cnt ; 
        else if( conv_mode == 3'b100 && done ) begin
            if(done_cnt == 31) done_cnt <= done_cnt ;
            else done_cnt <= done_cnt + 1 ;
        end
        else if( conv_mode == 3'b011 && done ) begin
            if(done_cnt == 63) done_cnt <= done_cnt ;
            else done_cnt <= done_cnt + 1 ;
        end
        else if( conv_mode == 3'b010 && done ) begin
            if(done_cnt == 127) done_cnt <= done_cnt ;
            else done_cnt <= done_cnt + 1 ;
        end
        else if( conv_mode == 3'b001 && done ) begin
            if(done_cnt == 255) done_cnt <= done_cnt ;
            else done_cnt <= done_cnt + 1 ;
        end    
        else  done_cnt <= done_cnt ;
    end
    
    always@(posedge s00_axi_aclk) begin
        if(rst) convdone_cnt <= 0 ;
        //else if(done_cnt == 255) done_cnt <= done_cnt ; 
        else if( conv_mode == 3'b100 && done_cnt == 31 ) begin
            if( convdone_cnt == 31 )
                convdone_cnt <= convdone_cnt ;
            else
                convdone_cnt <= convdone_cnt + 1 ;
        end
        else if( conv_mode == 3'b011 && done_cnt == 63 ) begin
            if( convdone_cnt == 15 )
                convdone_cnt <= convdone_cnt ;
            else
                convdone_cnt <= convdone_cnt + 1 ;
        end
        else if( conv_mode == 3'b010 && done_cnt == 127 ) begin
            if( convdone_cnt == 3 )
                convdone_cnt <= convdone_cnt ;
            else
                convdone_cnt <= convdone_cnt + 1 ;
        end
        else if( conv_mode == 3'b001 && done_cnt == 255 ) begin
            if( convdone_cnt == 3 )
                convdone_cnt <= convdone_cnt ;
            else
                convdone_cnt <= convdone_cnt + 1 ;    
        end    
        else  convdone_cnt <= convdone_cnt ;
    end     

    always@(posedge s00_axi_aclk) begin
        if( rst ) begin
            for(i=0;i<128;i=i+1) begin
                tempData[i] <= 0 ;
            end  
        end
        else if((conv_mode == 3'b100) && done) begin  
            tempData[done_cnt] <= tempData[done_cnt] + { {5{OutData[36]}}, OutData[36:5]} ;
        end    
        else if((conv_mode == 3'b011) && done) begin  
            tempData[done_cnt] <= tempData[done_cnt] + { {5{OutData[36]}}, OutData[36:5]} ;
        end        
        else if((conv_mode == 3'b010) && done) begin  
            tempData[done_cnt] <= tempData[done_cnt] + { {5{OutData[36]}}, OutData[36:5]} ;
        end
        else
            tempData[done_cnt] <= tempData[done_cnt] ;
    end
    
    assign convdone = ((conv_mode == 3'b100) && (done_cnt == 31)) ? 1 : 
                     ((conv_mode == 3'b011) && (done_cnt == 63)) ? 1 : 
                     ((conv_mode == 3'b010) && (done_cnt == 127)) ? 1 : 
                     ((conv_mode == 3'b001) && (done_cnt == 255)) ? 1 : 0 ;
                     
    always@(posedge s00_axi_aclk) begin
        if(rst) begin
            convdone_d <= 0 ;
        end
        else if(convdone) begin
            convdone_d <= 1 ;  // 
        end
        else
            convdone_d <= 0 ;
    end                      
                     
    assign bram_addra1 = (done || done_d) ? (
                        (conv_mode == 3'b100 && convdone_cnt == 31 && done_d ) ? done_cntd :
                        (conv_mode == 3'b011 && convdone_cnt == 15 && done_d ) ? done_cntd :
                        (conv_mode == 3'b010 && convdone_cnt == 3 && done_d ) ? done_cntd : 
                        (conv_mode == 3'b001) ? (done_cnt + (convdone_cnt * 256)) : 0 )
                        : alldone ? addra1 >> 2 : 0  ;
    assign bram_ena1 = (done || done_d) ? 1 : alldone ? ena1 : 0 ;
    assign bram_wea1 = (done || done_d) ? 1 : alldone ? wea1 : 0 ;

    assign bram_dina1 = (done || done_d) ? (
                        (conv_mode == 3'b100 && convdone_cnt == 31 && done_d ) ? tempData[done_cntd][36:5] :
                        (conv_mode == 3'b011 && convdone_cnt == 15 && done_d ) ? tempData[done_cntd][35:4] :
                        (conv_mode == 3'b010 && convdone_cnt == 3 && done_d ) ? tempData[done_cntd][33:2] : 
                        (conv_mode == 3'b001) ? OutData[36:5] : 0 ) 
                        : 0 ;
    assign douta1 = alldone ? bram_douta1 : 0 ;
    
    blk_mem_gen_1 bram1(.clka(s00_axi_aclk), .addra(bram_addra1), .dina(bram_dina1), .douta(bram_douta1), .wea(bram_wea1), .ena(bram_ena1)) ;   //  ?? input 
    
    assign alldone = alldone_keep ;

    always@(posedge s00_axi_aclk) begin
        if(rst)
            alldone_keep <= 0 ;
        else if((conv_mode == 3'b100) && (convdone_cnt == 31) && done_cnt == 31) begin
            alldone_keep <= 1 ;  // 
        end
        else if((conv_mode == 3'b011) && (convdone_cnt == 15) && done_cnt == 63) begin
            alldone_keep <= 1 ;  // 
        end
        else if((conv_mode == 3'b010) && (convdone_cnt == 3) && done_cnt == 127) begin
            alldone_keep <= 1 ;  // 
        end
        else if((conv_mode == 3'b001) && (convdone_cnt == 3) && bram_addra1 == 1023) begin
            alldone_keep <= 1 ;  // 
        end                
        else
            alldone_keep <= alldone_keep ;
    end
                     
    always@(posedge s00_axi_aclk) begin
        if(rst) all_cnt <= 0 ;
        // else if(cnt == 275) cnt <= cnt ; 
        else if((op_st && !alldone)) begin
            if(conv_mode == 3'b100 ) begin
                if(all_cnt == 1962) all_cnt <= all_cnt ;  // (58) * 32  = 1856 + 105(15*7) + 1
                else all_cnt <= all_cnt + 1 ;             // 1856 + (45*2) + 1 = 1947 NO
            end                
            else if(conv_mode == 3'b011 ) begin
                if(all_cnt == 1454) all_cnt <= all_cnt ; // (88 ) * 16 = 1408 +  45 (15*3) + 1   
                else all_cnt <= all_cnt + 1 ;            //   1454 +  18(6*3) = 
            end        
            else if(conv_mode == 3'b010 ) begin 
                if(all_cnt == 616) all_cnt <= all_cnt ; // //  (150) *4 = 600  + 15    +1  << dont know why add 15, waveform seems need me to do this, +1 because tempout delay one clock  
                else all_cnt <= all_cnt + 1 ;          // avoid set up timing vilation, use 25MHz,  need to add 6(2*3),   616 +  6 =  622
            end    
            else if(conv_mode == 3'b001 ) begin
                if(all_cnt == 1119) all_cnt <= all_cnt ; //  (276 ) *4 = 1104  + 15  << dont know why add 15(5*3), waveform seems need me to do this   (= 1119) with 50MHz
                else all_cnt <= all_cnt + 1 ;        // avoid set up timing vilation, use 25MHz,  need to add 6(2*3),   1119 +  6 = 1125
            end     
            else         
                all_cnt <= all_cnt + 1 ;
        end        
        else all_cnt <= all_cnt ;
    end
    
    always@(posedge s00_axi_aclk) begin
        if(kernel_in) channel_cnt <= 0 ;
        //else if(done_cnt == 255) done_cnt <= done_cnt ; 
        else if( conv_mode == 3'b100 && convdone_cnt == 31 && done_cnt == 31 ) begin
            if( channel_cnt == 63 )
                channel_cnt <= channel_cnt ;
            else
                channel_cnt <= channel_cnt + 1 ;
        end
        else if( conv_mode == 3'b011 && convdone_cnt == 15 && done_cnt == 63 ) begin
            if( channel_cnt == 31 )
                channel_cnt <= channel_cnt ;
            else
                channel_cnt <= channel_cnt + 1 ;
        end
        else if( conv_mode == 3'b010 && convdone_cnt == 3 && done_cnt == 127 ) begin
            if( channel_cnt == 15 )
                channel_cnt <= channel_cnt ;
            else
                channel_cnt <= channel_cnt + 1 ;    
        end    
        else  channel_cnt <= channel_cnt ;
    end
                             
	// User logic ends

	endmodule
