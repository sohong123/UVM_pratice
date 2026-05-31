# include <stdio.h>
# include <iostream>
# include <string>
# include <vector>
# include <stdlib.h>
# include <sstream>
# include <fstream> 
# include <math.h>

using namespace std;

int InputNum = 50 ;
vector< vector< vector<float> > > gInput ;
float input[276] ;
float input_FP[276] ;
int input_int[276] ;

float kernel1[4][21] ;
float kernel1_FP[4][21] ;
int kernel1_int[4][21] ;
float kernel2[16][4][23] ;
float kernel2_FP[16][4][23] ;
int kernel2_int[16][4][23] ;
float kernel3[32][16][25] ;
float kernel3_FP[32][16][25] ;
int kernel3_int[32][16][25] ;
float kernel4[64][32][27] ;
float kernel4_FP[64][32][27] ;
int kernel4_int[64][32][27] ;
float bias1[4] ;
float bias1_FP[4] ;
long long bias1_int[4] ;
float bias2[16] ;
float bias2_FP[16] ;
long long bias2_int[16] ;
float bias3[32] ;
float bias3_FP[32] ;
long long bias3_int[32] ;
float bias4[64] ;
float bias4_FP[64] ;
long long bias4_int[64] ;

float flatten[1024] ; 
float dense128[128][1024] ; 
float dense128_bias[128] ; 
float dense1_node[128] ; 
float dense15[15][128] ; 
float dense15_bias[15] ; 
float dense2_node[15] ;

float conv1[4][256] ;
float conv1_FP[4][256] ;
long long conv1_int[4][256] ;
float conv1_int_fp[4][256] ;

float maxPool1[4][128] ;
float maxPool1_FP[4][128] ;
int maxPool1_int[4][128] ;

float maxPool1_padding[4][150] ;
float maxPool1_FP_padding[4][150] ;
int maxPool1_int_padding[4][150] ;

float conv2[16][128] ;
float conv2_FP[16][128] ;
long long conv2_int[16][128] ;
float conv2_int_fp[16][128] ;
float conv2_FP_sum[16][128] ;


float maxPool2[16][64] ;
float maxPool2_FP[16][64] ;
int maxPool2_int[16][64] ;

float maxPool2_padding[16][88] ;
float maxPool2_FP_padding[16][88] ;
int maxPool2_int_padding[16][88] ;

float conv3[32][64] ;
float conv3_FP[32][64] ;
long long conv3_int[32][64] ;
float conv3_int_fp[32][64] ;
float conv3_FP_sum[32][64] ;


float averagePool3[32][32] ;
float averagePool3_FP[32][32] ;
int averagePool3_int[32][32] ;

float averagePool3_padding[32][58] ;
float averagePool3_FP_padding[32][58] ;
int averagePool3_int_padding[32][58] ;

float conv4[64][32] ;
float conv4_FP[64][32] ;
long long conv4_int[64][32] ;
float conv4_int_fp[64][32] ;
float conv4_FP_sum[64][32] ;


float maxPool4[64][16] ;
float maxPool4_FP[64][16] ;
int maxPool4_int[64][16] ;


void ReadInput() {
	fstream Infile, outfile;
	//outfile.open("./ecgOneD.txt") ;
	Infile.open( "../OneD_DataToBinary/ecgOneD.txt" );
	if (!Infile) {
		printf("Input File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 276 ; i++ ) {
			Infile >> input[i] ;
			//printf("input[%d] = %.15lf\n", i, input[i] ) ;
		} // for
	} // else
	
	Infile.close();

	
	for( int i = 0; i < 276; i++ ) {		
		input_FP[i] = floor(input[i] * 16384 ) / 16384 ;
		//printf("input_FP[%d] = %.15lf\n", i, input_FP[i] ) ;
		input_int[i] = floor(input[i] * 16384 ) ;
		/*if( i < 275 )
			outfile << input_int[i] << "\n" ;
		else
			outfile << input_int[i] ;*/ 
		printf("input_int[%d] = %d\n", i, input_int[i] ) ;
	} // for

	
	for (int i = 31; i >= 0; i--) {   // test left shift
		if ((-54) & (1 << i))
			printf("1") ;
		else
		    printf("0") ;
	} // for
	printf("\n") ;
} // ReadInput


void Readweight() {
	fstream fin0, fin1, fin2, fin3, fin4 ;
    fstream fin5, fin6, fin7 ;
    fstream outfile ;
    //outfile.open("./kernel2-4.txt") ;
	fin0.open( "../OneD_DataToBinary/kernel1.txt" );
	if (!fin0) {
		printf("Weight1 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 21 ; i++ ) {
			for( int j = 0 ; j < 4 ; j++ ) {
				fin0 >> kernel1[j][i] ;
				//printf("kernel1[%d][%d] = %.10lf\n", j, i, kernel1[j][i] ) ;
				kernel1_FP[j][i] = floor( (kernel1[j][i]) * 65536 ) / 65536 ;
				kernel1_int[j][i] = floor( (kernel1[j][i]) * 65536 ) ;
				printf("kernel1_int[%d][%d] = %d\n", j, i, kernel1_int[j][i] ) ;				
			} // for
		} // for
	} // else
	fin0.close();
	
	fin1.open( "../OneD_DataToBinary/kernel2.txt" );
	if (!fin1) {
		printf("Weight2 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 23 ; i++ ) {
			for( int j = 0 ; j < 4 ; j++ ) {
				for( int k = 0 ; k < 16 ; k++ ) {
					fin1 >> kernel2[k][j][i] ;
					kernel2_int[k][j][i] = floor( (kernel2[k][j][i]) * 32768 ) ;
					if ( kernel2[k][j][i] > 0.9999 ) printf("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa") ;
					if ( kernel2[k][j][i] < -1.0000 ) printf("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq") ;
					/*if( (j == 3) && (i < 23) && (k == 0))
						outfile << kernel2_int[k][j][i] << "\n" ;*/ 
						
				} // for
			} // for
		} // for
		/*for(int i = 0; i < 23 ; i++ ) {
			printf("kernel2_int[0][0][%d] = %d\n", i, kernel2_int[0][0][i] ) ;	
		} // for*/
	} // else
	fin1.close();
	
	fin2.open( "../OneD_DataToBinary/kernel3.txt" );
	if (!fin2) {
		printf("Weight3 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 25 ; i++ ) {
			for( int j = 0 ; j < 16 ; j++ ) {
				for( int k = 0 ; k < 32 ; k++ ) {
					fin2 >> kernel3[k][j][i] ;
					kernel3_int[k][j][i] = floor( (kernel3[k][j][i]) * 32768 ) ;   //  [2,14]
					if ( kernel3[k][j][i] > 0.9999 ) printf("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa") ;
					if ( kernel3[k][j][i] < -1.0000 ) printf("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq") ;
					//printf("kernel[%d][%d] = %f\n", j, i, kernel[j][i] ) ;
				} // for				
			} // for
		} // for
	} // else
	fin2.close();
	
	fin3.open( "../OneD_DataToBinary/kernel4.txt" );
	if (!fin3) {
		printf("Weight4 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 27 ; i++ ) {
			for( int j = 0 ; j < 32 ; j++ ) {
				for( int k = 0 ; k < 64 ; k++ ) {
					fin3 >> kernel4[k][j][i] ;
					kernel4_int[k][j][i] = floor( (kernel4[k][j][i]) * 32768 ) ;   //  [2,14]
					if ( kernel4[k][j][i] > 0.9999 ) printf("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa") ;
					if ( kernel4[k][j][i] < -1.0000 ) printf("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq") ;
					//printf("kernel[%d][%d] = %f\n", j, i, kernel[j][i] ) ;
				} // for
			} // for
		} // for
	} // else
	fin3.close();
	
	fin4.open( "../OneD_DataToBinary/dense128.txt" );
	if (!fin4) {
		printf("dense128 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 1024 ; i++ ) {
			for( int j = 0 ; j < 128 ; j++ ) {
				fin4 >> dense128[j][i] ;
				//printf("kernel1_int[%d][%d] = %d\n", j, i, kernel1_int[j][i] ) ;				
			} // for
		} // for
	} // else
	fin4.close();
	
	fin5.open( "../OneD_DataToBinary/dense15.txt" );
	if (!fin5) {
		printf("dense15 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 128 ; i++ ) {
			for( int j = 0 ; j < 15 ; j++ ) {
				fin5 >> dense15[j][i] ;
				//printf("kernel1_int[%d][%d] = %d\n", j, i, kernel1_int[j][i] ) ;				
			} // for
		} // for
	} // else
	fin5.close();	
} // Readweight

void Readbias() {
	fstream Infile;
	
	Infile.open( "../OneD_DataToBinary/bias1.txt" );
	if (!Infile) {
		printf("Bias1 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 4 ; i++ ) {
			Infile >> bias1[i] ;			 
    		//bias1_FP[i] = floor( bias1[i] * 8192 ) / 8192 ;    // 8192
    		//bias1_int[i] = floor( bias1[i] * 8192 ) ;
			printf("bias1[%d] = %.10lf\n", i, bias1[i] ) ;
		} // for
	} // else
	Infile.close();
	
	Infile.open( "../OneD_DataToBinary/bias2.txt" );
	if (!Infile) {
		printf("Bias2 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 16 ; i++ ) {
			Infile >> bias2[i] ;			 
			printf("bias2[%d] = %.10lf\n", i, bias2[i] ) ;
		} // for
	} // else
	Infile.close();
	
	Infile.open( "../OneD_DataToBinary/bias3.txt" );
	if (!Infile) {
		printf("Bias3 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 32 ; i++ ) {
			Infile >> bias3[i] ;			 
			//printf("bias1[%d] = %lf\n", i, bias1[i] ) ;
		} // for
	} // else
	Infile.close();
	
	Infile.open( "../OneD_DataToBinary/bias4.txt" );
	if (!Infile) {
		printf("Bias4 File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 64 ; i++ ) {
			Infile >> bias4[i] ;			 
			//printf("bias1[%d] = %lf\n", i, bias1[i] ) ;
		} // for
	} // else
	Infile.close();
	
	Infile.open( "../OneD_DataToBinary/dense128_bias.txt" );
	if (!Infile) {
		printf("dense128_bias File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 128 ; i++ ) {
			Infile >> dense128_bias[i] ;			 
			//printf("bias1[%d] = %lf\n", i, bias1[i] ) ;
		} // for
	} // else
	Infile.close();
	
	Infile.open( "../OneD_DataToBinary/dense15_bias.txt" );
	if (!Infile) {
		printf("dense15_Bias File Open err!!\n");
	} // if
	else {
		for( int i = 0 ; i < 15 ; i++ ) {
			Infile >> dense15_bias[i] ;			 
			//printf("bias1[%d] = %lf\n", i, bias1[i] ) ;
		} // for
	} // else
	Infile.close();		
} // Readbias

void Conv1() {
	for ( int k = 0 ; k < 4 ; k++ ) {
		for ( int i = 0 ; i < 256 ; i++ ) {
			float acc = 0.0 ;
			float acc_FP = 0.0 ;
			long long acc_int = 0 ;
			//int acc_int = 0 ;
			for ( int j = 0; j < 21; j++ ) {
				acc += input[j+i] * kernel1[k][j] ;
				//acc_FP += input_FP[j+i] * kernel1_FP[k][j] ;
				//printf("conv1[%d] = %lf\n", i, acc_FP) ;
				acc_int += input_int[j+i] * kernel1_int[k][j] ;
			} // for
			acc_int = (acc_int >> 5) ;   //   (/32)*/
			acc_FP = ( float(acc_int) / 16384 ) / 65536 *32 ;  // 16384 * 65536 
			//printf( "[%d]%lf %.10lf %d\n", i+1, acc, acc_FP, acc_int ) ;
			
			//printf( "conv1[%d][%d] %.10lf %.10lf\n", k, i, acc, acc_FP ) ;
				
			acc += bias1[k] ;          // use[0] because now just test No.1 channel
			acc_FP += bias1[k] ;
			
			if ( acc < 0.0 ) acc = 0.0 ;   // because function is relu, so lower than 0 become 0 .
			conv1[k][i] = acc ;
			if ( acc_FP < 0.0 ) acc_FP = 0.0 ;
			conv1_FP[k][i] = acc_FP ;
			/*
			if ( acc_int < 0 ) acc_int = 0 ;
			conv1_int[k][i] = acc_int ;*/			
			printf( "conv1[%d][%d] %.10lf %.10lf %d\n", k, i, conv1[k][i], conv1_FP[k][i], acc_int) ;
		} // for
	} // for
} // Conv1

void MaxPool1() {
	for ( int k = 0 ; k < 4 ; k++ ) {
		for ( int i = 0 ; i < 256 ; i = i+2 ) {
			float max = 0.0 ;
			float max_FP = 0.0 ;
			//long long max_int = 0 ;
			for ( int j = 0; j < 3; j++ ) {
				if( i == 254 ) {
					if( j == 2 ) {
						if( conv1[k][i+j-1] > max ) 
							max = conv1[k][i+j-1] ;
						if( conv1_FP[k][i+j-1] > max_FP ) 
							max_FP = conv1_FP[k][i+j-1] ;
					} // if
					else {
						if( conv1[k][i+j] > max ) 
							max = conv1[k][i+j] ;
						if( conv1_FP[k][i+j] > max_FP ) 
							max_FP = conv1_FP[k][i+j] ;	
					} // else
				} // if
				else {
					if( conv1[k][i+j] > max ) 
						max = conv1[k][i+j] ;
					if( conv1_FP[k][i+j] > max_FP ) 
						max_FP = conv1_FP[k][i+j] ;
					
					/*if( conv1[k][i+j] > max_int ) 
						max_int = conv1_int[k][i+j] ;*/
				} // else
			} // for
			
			maxPool1[k][i/2] = max ;
			maxPool1_FP[k][i/2] = max_FP ;
			//maxPool1_int[k][i/2] = max_int ;
			
			/*if(k==2)
				printf( "maxPool1[%d][%d] = %.10lf\n", k, i/2+1, maxPool1[k][i/2]) ;*/
			
			if ( maxPool1_FP[k][i/2] > 1.9999 ) printf("shitshitshitshitshitshitshitshitshit") ;
			if ( maxPool1_FP[k][i/2] < -2.0000 ) printf("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq") ;
		} // for
    } // for
    //printf( "%.10lf\n" , maxPool1[3][127]) ;
} // MaxPool1()

void MaxPool1_padding() {
	fstream outfile ;
	outfile.open("./layer2-1.txt") ;
	for ( int k = 0 ; k < 4 ; k++ ) {
		for ( int i = 0 ; i < 150 ; i++ ) {
			if( i < 11 ) {
				maxPool1_padding[k][i] = 0.0 ;
				maxPool1_FP_padding[k][i] = 0.0 ;
				maxPool1_int_padding[k][i] = 0 ;
			} // if
			else if( i > 138 ) {
				maxPool1_padding[k][i] = 0.0 ;
				maxPool1_FP_padding[k][i] = 0.0 ;
				maxPool1_int_padding[k][i] = 0 ;
			} // if
			else {
				maxPool1_padding[k][i] =  maxPool1[k][i-11] ;
				maxPool1_FP_padding[k][i] = maxPool1_FP[k][i-11] ;
				maxPool1_int_padding[k][i] = floor( (maxPool1_FP_padding[k][i]) * 16384 ) ;    
			} // else
			/*if( (i < 150) )
				outfile << maxPool1_int_padding[k][i] << "\n" ;*/ 
			
			/*if(k==3)
				printf("maxPool_padding[%d][%d] = %.10lf, maxPool1__int_padding[%d][%d] = %d\n", k, i+1, maxPool1_padding[k][i], k, i+1, maxPool1_int_padding[k][i]) ;*/
		} // for
    } // for
} // MaxPool1_padding()

void Conv2() {
	for ( int filter = 0 ; filter < 16 ; filter++ ) {
		float img[4][128] = {0.0} ;
		float img_FP[4][128] = {0.0} ;
		long long img_int[4][128] = {0} ;
		long long acc_sum[128] = {0} ;
		for ( int channel = 0 ; channel < 4 ; channel++ ) {	
			for ( int i = 0 ; i < 128 ; i++ ) {
				float acc = 0.0 ; 
				float acc_FP = 0.0 ; 
				long long acc_int = 0 ;
				for ( int h = 0; h < 23; h++ ) {
					acc += maxPool1_padding[channel][i+h] * kernel2[filter][channel][h] ;
					acc_int += maxPool1_int_padding[channel][i+h] * kernel2_int[filter][channel][h] ;
				} // for
				acc_int = (acc_int >> 5) ;   //   (/32)*/
				acc_sum[i] += acc_int ;
				acc_FP = ( float(acc_int) / 16384 ) / 32768 *32 ;  // ( 16384 maxpoolpadding for conv2 input )  *  ( 32768  kernel2 fix size )
			    img[channel][i] = acc ;
			    img_FP[channel][i] = acc_FP ;
			    /*if(filter == 0 || filter == 1) 
			    	printf("conv2_hw[%d][%d][%d] = %.10lf %d\n", filter, channel, i, img_FP[channel][i], acc_int ) ;*/ 
			} // for
				
		} // for
		
		// after all channel done, do the add bias movement ;
		
		for ( int channel = 0 ; channel < 4 ; channel++ ) {
			for ( int i = 0 ; i < 128 ; i++ ) { 
				conv2[filter][i] += img[channel][i] ;
				conv2_FP[filter][i] += img_FP[channel][i] ;
			} // for
		} // for
		
		for(int i = 0; i < 128; i++ ) {
		
			acc_sum[i] = (acc_sum[i] >> 2 ) ;
			conv2_FP_sum[filter][i] = ( float(acc_sum[i]) / 16384 ) / 32768 *32 * 4 ;
			//printf("filter_add conv2_hw[%d][%d] = %.10lf, %.10lf\n", filter, i, conv2_FP[filter][i], conv2_FP_sum[filter][i] ) ;
		}

		for ( int i = 0 ; i < 128 ; i++ ) { 
			conv2[filter][i] += bias2[filter] ;
			conv2_FP[filter][i] += bias2[filter] ;
			conv2_FP_sum[filter][i] += bias2[filter] ;
			//printf("conv2[%d][%d] = %.10lf, conv2_FP[%d][%d] = %.10lf\n", filter, i+1, conv2[filter][i], filter, i+1, conv2_FP[filter][i]) ;
			// do relu function at here ;
			if ( conv2[filter][i] < 0.0 ) 
	        	conv2[filter][i] = 0 ;    
	      	if ( conv2_FP[filter][i] < 0.0 ) 
	        	conv2_FP[filter][i] = 0 ;
	        if ( conv2_FP_sum[filter][i] < 0.0 ) 
	        	conv2_FP_sum[filter][i] = 0 ;	
			/*if(filter == 15)	 
	        	printf("conv2[%d][%d] = %.10lf, conv2_FP[%d][%d] = %.10lf, conv2_FP_sum[%d][%d] = %.10lf\n", filter, i, conv2[filter][i], filter, i, conv2_FP[filter][i], filter, i, conv2_FP_sum[filter][i]) ;*/
		} // for
	} // for	
} // Conv2

void MaxPool2() {
	for ( int k = 0 ; k < 16 ; k++ ) {
		for ( int i = 0 ; i < 128 ; i = i+2 ) {
			float max = 0.0 ;
			float max_FP = 0.0 ;
			//long long max_int = 0 ;
			for ( int j = 0; j < 3; j++ ) {
				if( i == 126 ) {
					if( j == 2 ) {
						if( conv2[k][i+j-1] > max ) 
							max = conv2[k][i+j-1] ;
						if( conv2_FP[k][i+j-1] > max_FP ) 
							max_FP = conv2_FP[k][i+j-1] ;
					} // if
					else {
						if( conv2[k][i+j] > max ) 
							max = conv2[k][i+j] ;
						if( conv2_FP[k][i+j] > max_FP ) 
							max_FP = conv2_FP[k][i+j] ;	
					} // else
				} // if
				else {
					if( conv2[k][i+j] > max ) 
						max = conv2[k][i+j] ;
					if( conv2_FP[k][i+j] > max_FP ) 
						max_FP = conv2_FP[k][i+j] ;
					
					/*if( conv1[k][i+j] > max_int ) 
						max_int = conv1_int[k][i+j] ;*/
				} // else			
			} // for
			
			maxPool2[k][i/2] = max ;
			maxPool2_FP[k][i/2] = max_FP ;
			//maxPool1_int[k][i/2] = max_int ;
			
			/*if(k==0)
				printf( "maxPool2[%d][%d] = %.10lf, maxPool2_FP[%d][%d] = %.10lf\n", k, i/2+1, maxPool2[k][i/2], k, i/2+1, maxPool2_FP[k][i/2]) ;*/ 
			
			if ( maxPool2_FP[k][i/2] > 3.9999 ) printf("shitshitshitshitshitshitshitshitshit") ;    //  [2,13]
			if ( maxPool2_FP[k][i/2] < -4.0000 ) printf("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq") ;
		} // for
    } // for
    //printf( "%.10lf\n" , maxPool1[3][127]) ;
} // MaxPool2()

void MaxPool2_padding() {
	for ( int k = 0 ; k < 16 ; k++ ) {
		for ( int i = 0 ; i < 88 ; i++ ) {
			if( i < 12 ) {
				maxPool2_padding[k][i] = 0.0 ;
				maxPool2_FP_padding[k][i] = 0.0 ;
				maxPool2_int_padding[k][i] = 0 ;
			} // if
			else if( i > 75 ) {
				maxPool2_padding[k][i] = 0.0 ;
				maxPool2_FP_padding[k][i] = 0.0 ;
				maxPool2_int_padding[k][i] = 0 ;
			} // if
			else {
				maxPool2_padding[k][i] =  maxPool2[k][i-12] ;
				maxPool2_FP_padding[k][i] = maxPool2_FP[k][i-12] ;
				maxPool2_int_padding[k][i] = floor( maxPool2_FP_padding[k][i] * 8192 ) ;  // [2,13]  
			} // else
			/*if(k==0)
				printf("maxPool_padding[%d][%d] = %.15lf, maxPool2__int_padding[%d][%d] = %d\n", k, i+1, maxPool2_padding[k][i], k, i+1, maxPool2_int_padding[k][i]) ;*/ 
		} // for
    } // for
} // MaxPool2_padding()

void Conv3() {
	for ( int filter = 0 ; filter < 32 ; filter++ ) {
		float img[16][64] = {0.0} ;
		float img_FP[16][64] = {0.0} ;
		long long img_int[16][64] = {0} ;
		long long acc_sum[64] = {0} ;
		for ( int channel = 0 ; channel < 16 ; channel++ ) {	
			for ( int i = 0 ; i < 64 ; i++ ) {
				float acc = 0.0 ; 
				float acc_FP = 0.0 ; 
				long long acc_int = 0 ;
				for ( int h = 0; h < 25; h++ ) {
					acc += maxPool2_padding[channel][i+h] * kernel3[filter][channel][h] ;
					acc_int += maxPool2_int_padding[channel][i+h] * kernel3_int[filter][channel][h] ;
				} // for
				acc_int = (acc_int >> 5) ;   //   (/32)*/
				acc_sum[i] += acc_int ;
				acc_FP = ( float(acc_int) / 8192 ) / 32768 *32 ;  // ( 8192 maxpoolpadding for conv3 input )  *  ( 32768  kernel3 fix size )
				/*if( (filter == 0) && (channel == 0) ) 
			    	printf("acc = %.10lf, acc_FP = %.10lf\n", acc, acc_FP ) ;*/
			    img[channel][i] = acc ;
			    img_FP[channel][i] = acc_FP ;
			    //printf("conv3_hw[%d][%d][%d] = %.10lf\n", filter, channel, i, img_FP[channel][i] ) ;
			} // for
				
		} // for
		
		// after all channel done, do the add bias movement ;
		
		for ( int channel = 0 ; channel < 16 ; channel++ ) {
			for ( int i = 0 ; i < 64 ; i++ ) { 
				conv3[filter][i] += img[channel][i] ;
				conv3_FP[filter][i] += img_FP[channel][i] ;
			} // for
		} // for

		for(int i = 0; i < 64; i++ ) {
		
			acc_sum[i] = (acc_sum[i] >> 4 ) ;
			conv3_FP_sum[filter][i] = ( float(acc_sum[i]) / 8192 ) / 32768 *32 * 16 ;
			printf("filter_add conv3_hw[%d][%d] = %.10lf, %.10lf, %.10lf\n", filter, i, conv3[filter][i], conv3_FP[filter][i], conv3_FP_sum[filter][i] ) ;
		}

		for ( int i = 0 ; i < 64 ; i++ ) { 
			conv3[filter][i] += bias3[filter] ;
			conv3_FP[filter][i] += bias3[filter] ;
			conv3_FP_sum[filter][i] += bias3[filter] ;
			//printf("conv3[%d][%d] = %.10lf, conv3_FP[%d][%d] = %.10lf\n", filter, i+1, conv3[filter][i], filter, i+1, conv3_FP[filter][i]) ;
			// do relu function at here ;
			if ( conv3[filter][i] < 0.0 ) 
	        	conv3[filter][i] = 0 ;    
	      	if ( conv3_FP[filter][i] < 0.0 ) 
	        	conv3_FP[filter][i] = 0 ;
	        if ( conv3_FP_sum[filter][i] < 0.0 ) 
	        	conv3_FP_sum[filter][i] = 0 ;	
				 
	        	//printf("conv3[%d][%d] = %.10lf, conv3_FP[%d][%d] = %.10lf, conv3_FP_sum[%d][%d] = %.10lf\n", filter, i, conv3[filter][i], filter, i, conv3_FP[filter][i], filter, i, conv3_FP_sum[filter][i]) ;
		} // for
	} // for	
} // Conv3

void AveragePool3() {
	for ( int k = 0 ; k < 32 ; k++ ) {
		for ( int i = 0 ; i < 64 ; i = i+2 ) {
			float average = 0.0 ;
			float average_FP = 0.0 ;
			//long long max_int = 0 ;
			for ( int j = 0; j < 3; j++ ) {
				if( i == 62 ) {
					if( j == 2 ) {
						average = average ;
						average_FP = average_FP ;
					} // if
					else {
						average += conv3[k][i+j] ;
						average_FP += conv3_FP[k][i+j] ;
					} // else
				} // if
				else {
					average += conv3[k][i+j] ;
					average_FP += conv3_FP[k][i+j] ;
				} // else			
			} // for
			if( i == 62 ) {
				averagePool3[k][i/2] = ( average / 2 ) ;
				averagePool3_FP[k][i/2] = ( average_FP / 2 ) ;
				//maxPool1_int[k][i/2] = max_int ;
			} // if
			else {
				averagePool3[k][i/2] = ( average / 3 ) ;
				averagePool3_FP[k][i/2] = ( average_FP / 3 ) ;
				//maxPool1_int[k][i/2] = max_int ;
			} // else
			
			/*if(k==0)
				printf( "averagePool3[%d][%d] = %.10lf, averagePool3_FP[%d][%d] = %.10lf\n", k, i/2, averagePool3[k][i/2], k, i/2, averagePool3_FP[k][i/2]) ;*/ 
			if ( averagePool3_FP[k][i/2] > 3.9999 ) printf("shitshitshitshitshitshitshitshitshit") ;    //  [2,13]
			if ( averagePool3_FP[k][i/2] < -4.0000 ) printf("qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq") ;
		} // for
    } // for
} // AveragePool3()

void AveragePool3_padding() {
	for ( int k = 0 ; k < 32 ; k++ ) {
		for ( int i = 0 ; i < 58 ; i++ ) {
			if( i < 13 ) {
				averagePool3_padding[k][i] = 0.0 ;
				averagePool3_FP_padding[k][i] = 0.0 ;
				averagePool3_int_padding[k][i] = 0 ;
			} // if
			else if( i > 44 ) {
				averagePool3_padding[k][i] = 0.0 ;
				averagePool3_FP_padding[k][i] = 0.0 ;
				averagePool3_int_padding[k][i] = 0 ;
			} // if
			else {
				averagePool3_padding[k][i] =  averagePool3[k][i-13] ;
				averagePool3_FP_padding[k][i] = averagePool3_FP[k][i-13] ;
				averagePool3_int_padding[k][i] = floor( averagePool3_FP_padding[k][i] * 8192 ) ;  // [2,13]  
			} // else
			
				//printf("averagePool3_padding[%d][%d] = %.15lf, averagePool3_int_padding[%d][%d] = %d\n", k, i, averagePool3_padding[k][i], k, i, averagePool3_int_padding[k][i]) ;
		} // for
    } // for
} // AveragePool3_padding()

void Conv4() {
	for ( int filter = 0 ; filter < 64 ; filter++ ) {
		float img[32][32] = {0.0} ;
		float img_FP[32][32] = {0.0} ;
		long long img_int[32][32] = {0} ;
		long long acc_sum[32] = {0} ;
		for ( int channel = 0 ; channel < 32 ; channel++ ) {	
			for ( int i = 0 ; i < 32 ; i++ ) {
				float acc = 0.0 ; 
				float acc_FP = 0.0 ; 
				long long acc_int = 0 ;
				for ( int h = 0; h < 27; h++ ) {
					acc += averagePool3_padding[channel][i+h] * kernel4[filter][channel][h] ;
					acc_int += averagePool3_int_padding[channel][i+h] * kernel4_int[filter][channel][h] ;
				} // for
				acc_int = (acc_int >> 5) ;   //   (/32)*/
				acc_sum[i] += acc_int ;
				acc_FP = ( float(acc_int) / 8192 ) / 32768 *32 ;  // ( 8192 averagepoolpadding for conv4 input )  *  ( 32768  kernel4 fix size )
			    img[channel][i] = acc ;
			    img_FP[channel][i] = acc_FP ;
			    /*if( filter == 55 )
			    	printf("conv4_hw[%d][%d][%d] = %.10lf\n", filter, channel, i, img_FP[channel][i] ) ;*/ 
			} // for
				
		} // for
		
		// after all channel done, do the add bias movement ;
		
		for ( int channel = 0 ; channel < 32 ; channel++ ) {
			for ( int i = 0 ; i < 32 ; i++ ) { 
				conv4[filter][i] += img[channel][i] ;
				conv4_FP[filter][i] += img_FP[channel][i] ;
			} // for
		} // for

		for(int i = 0; i < 32; i++ ) {
		
			acc_sum[i] = (acc_sum[i] >> 5) ;
			conv4_FP_sum[filter][i] = ( float(acc_sum[i]) / 8192 ) / 32768 *32 *32 ;
			//printf("filter_add conv4_hw[%d][%d] = %.10lf, %.10lf, %.10lf\n", filter, i, conv4[filter][i], conv4_FP[filter][i], conv4_FP_sum[filter][i] ) ;
		}

		for ( int i = 0 ; i < 32 ; i++ ) { 
			conv4[filter][i] += bias4[filter] ;
			conv4_FP[filter][i] += bias4[filter] ;
			conv4_FP_sum[filter][i] += bias4[filter] ;
			// do relu function at here ;
			if ( conv4[filter][i] < 0.0 ) 
	        	conv4[filter][i] = 0 ;    
	      	if ( conv4_FP[filter][i] < 0.0 ) 
	        	conv4_FP[filter][i] = 0 ;
	        if ( conv4_FP_sum[filter][i] < 0.0 ) 
	        	conv4_FP_sum[filter][i] = 0 ;	
				 
	        	//printf("conv4[%d][%d] = %.10lf, conv4_FP[%d][%d] = %.10lf, conv4_FP_sum[%d][%d] = %.10lf\n", filter, i, conv4[filter][i], filter, i, conv4_FP[filter][i], filter, i, conv4_FP_sum[filter][i]) ;
		} // for
	} // for	
} // Conv4

void MaxPool4() {
	for ( int k = 0 ; k < 64 ; k++ ) {
		for ( int i = 0 ; i < 32 ; i = i+2 ) {
			float max = 0.0 ;
			float max_FP = 0.0 ;
			//long long max_int = 0 ;
			for ( int j = 0; j < 3; j++ ) {
				if( i == 30 ) {
					if( j == 2 ) {
						if( conv4[k][i+j-1] > max ) 
							max = conv4[k][i+j-1] ;
						if( conv4_FP[k][i+j-1] > max_FP ) 
							max_FP = conv4_FP[k][i+j-1] ;
					} // if
					else {
						if( conv4[k][i+j] > max ) 
							max = conv4[k][i+j] ;
						if( conv4_FP[k][i+j] > max_FP ) 
							max_FP = conv4_FP[k][i+j] ;	
					} // else
				} // if
				else {
					if( conv4[k][i+j] > max ) 
						max = conv4[k][i+j] ;
					if( conv4_FP[k][i+j] > max_FP ) 
						max_FP = conv4_FP[k][i+j] ;
					
					/*if( conv1[k][i+j] > max_int ) 
						max_int = conv1_int[k][i+j] ;*/
				} // else			
			} // for
			
			maxPool4[k][i/2] = max ;
			maxPool4_FP[k][i/2] = max_FP ;
			//maxPool1_int[k][i/2] = max_int ;
			
			/*if(k==0)
				printf( "maxPool2[%d][%d] = %.10lf, maxPool2_FP[%d][%d] = %.10lf\n", k, i/2+1, maxPool2[k][i/2], k, i/2+1, maxPool2_FP[k][i/2]) ;*/
			
			
		} // for
    } // for
    //printf( "%.10lf\n" , maxPool1[3][127]) ;
} // MaxPool4()

void Flatten() {

  int k = 0 ;
  for ( int i = 0 ; i < 16 ; i++ ) {
      for ( int channel = 0 ; channel < 64 ; channel++, k++ ) {
    	  //flatten[k] = maxPool4_FP[channel][i] ;  // ºâfixed point
		  //printf("Now is fixed point!!!!!!!!!\n") ;  
    	  flatten[k] = maxPool4[channel][i] ;       // ºâfloat point
		  //if( (i == 0) && (channel == 0)) printf("Now is floating point!!!!!!!!!\n") ; 
	  } // for
  } // for

} // Flatten()

void Dense1() {

  for ( int i = 0 ; i < 128 ; i++ ) {
  	dense1_node[i] = 0.0 ;

	for ( int j = 0 ; j < 1024 ; j++ )
  	  dense1_node[i] = dense1_node[i] + flatten[j] * dense128[i][j] ;

	dense1_node[i] = dense1_node[i] + dense128_bias[i] ;

	if ( dense1_node[i] < 0.0 )
	  dense1_node[i] = 0.0 ;

	// printf( "dense1_node[%d] %lf\n", i, dense1_node[i] ) ;

  } // for

} // Dense1()

void Dense2() {

  for ( int i = 0 ; i < 15 ; i++ ) {

  	dense2_node[i] = 0.0 ;
  	for ( int j = 0 ; j < 128 ; j++ )
  	  dense2_node[i] = dense2_node[i] + dense1_node[j] * dense15[i][j] ;

  	dense2_node[i] = dense2_node[i] + dense15_bias[i] ;

    // printf( "dense2_node[%d] %lf\n", i, dense2_node[i] ) ;

  } // for

} // Dense2()

void Softmax() {

  double sum = 0.0 ;

  for ( int i = 0 ; i < 15 ; i++ ) {
  	dense2_node[i] = exp( dense2_node[i] ) ;
  	sum = sum + dense2_node[i] ;
  } // for

  for ( int i = 0 ; i < 15 ; i++ ) {
    dense2_node[i] = dense2_node[i] / sum ;
	printf( "dense2_node[%d] %.10f\n", i, dense2_node[i] )  ;
  } // for

} // Softmax

double SQNR( int mode, int channel, int which, int size ) {
	
  double S = 0.0 ; 
  double A = 0.0 ; 
  double B = 0.0 ;
  int cnt = 0 ; 
  for ( int Channel = 0 ; Channel < channel ; Channel++ ) {
  	
    for ( int i = 0 ; i < size ; i++ ) {
		if ( mode == 1 ) { // conv1_each, channel = 1, size = 256
          A += conv1[which][i] ; 
	      B += conv1_FP[which][i] ; 
        } // else if
  	    else if ( mode == 2 ) { // conv1_total, channel = 4, size = 256  
          A += conv1[Channel][i] ; 
	      B += conv1_FP[Channel][i] ;
        } // else if 
  	    else if ( mode == 3 ) { // maxPool1_each, channel = 1, size = 128 
          A += conv2[Channel][i] ; 
	      B += conv2_FP[Channel][i] ;
        } // else if 
  	    else if ( mode == 4 ) {   
          A += conv3[Channel][i] ; 
	      B += conv3_FP[Channel][i] ;
        } // else if
  	    else if ( mode == 5 ) {   
          A += conv4[Channel][i] ; 
	      B += conv4_FP[Channel][i] ;
        } // else if
  	    else if ( mode == 6 ) {   
          A += conv2[Channel][i] ; 
	      B += conv2_FP_sum[Channel][i] ;
        } // else if
        else if ( mode == 7 ) {   
          A += conv2_FP[Channel][i] ; 
	      B += conv2_FP_sum[Channel][i] ;
        } // else if
  	    else if ( mode == 8 ) {   
          A += conv3[Channel][i] ; 
	      B += conv3_FP_sum[Channel][i] ;
        } // else if
        else if ( mode == 9 ) {   
          A += conv3_FP[Channel][i] ; 
	      B += conv3_FP_sum[Channel][i] ;
        } // else if        
	    cnt++ ;  
    } // for 
  } // for 
  
  A = A / cnt ; 
  B = B / cnt ; 
  S = 10*log10( (A*A)/( (A-B)*(A-B) ) ) ;    
  return S ;

} // SQNR()

int main( void ) {               
	printf("Welcome !\n") ; 
    ReadInput() ;
    Readweight() ;
    Readbias() ;
    
	Conv1() ;
	MaxPool1() ;
	MaxPool1_padding() ;
	Conv2() ;
	MaxPool2() ;
	MaxPool2_padding() ;
	Conv3() ;
	AveragePool3() ;
	AveragePool3_padding() ;
	Conv4() ;
	MaxPool4() ;
	Flatten() ;
	Dense1() ;
	Dense2() ;
	Softmax() ;
	
	printf( "SQNR_conv1 %lf\n", SQNR( 2, 4, 0, 256 ) ) ;
	printf( "SQNR_conv2 %lf\n", SQNR( 3, 16, 0, 128 ) ) ;
	printf( "SQNR_conv3 %lf\n", SQNR( 4, 32, 0, 64 ) ) ;
	printf( "SQNR_conv4 %lf\n", SQNR( 5, 64, 0, 32 ) ) ;
	printf( "SQNR_conv2 with filter_add %lf\n", SQNR( 6, 16, 0, 128 ) ) ;
	printf( "SQNR_conv2_FP compare filter_add %lf\n", SQNR( 7, 16, 0, 128 ) ) ;
	printf( "SQNR_conv3 with filter_add %lf\n", SQNR( 8, 32, 0, 64 ) ) ;
	printf( "SQNR_conv3_FP compare filter_add %lf\n", SQNR( 9, 32, 0, 64 ) ) ;
	printf("Thanks for using! ") ;
} // main()
