SIM ?= questa
TEST ?= myip_conv1d_test
DPI_CPP := ./dpi/conv1d_dpi.cpp
DPI_CXXFLAGS := -std=c++11

all: run

compile:
	vlib work
	vlog -sv -timescale 1ns/1ps -ccflags "$(DPI_CXXFLAGS)" -f filelist.f $(DPI_CPP)

run: compile
	vsim -c tb_top +UVM_TESTNAME=$(TEST) -do "run -all; quit -f"

compile_cov:
	vlib work
	vlog -sv -cover bcst -timescale 1ns/1ps -ccflags "$(DPI_CXXFLAGS)" -f filelist.f $(DPI_CPP)

run_cov: compile_cov
	vsim -c -coverage tb_top +UVM_TESTNAME=$(TEST) -do "run -all; coverage save -onexit cov.ucdb; quit -f"

clean:
	-del /q work transcript vsim.wlf 2>nul || exit 0
	rmdir /s /q work 2>nul || exit 0
