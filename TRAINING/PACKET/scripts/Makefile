SIM = vsim
VLOG = vlog
VSIM_FLAGS = -c -do \"run -all; quit\"

all: compile run

compile:
	\ -f scripts/compile.f

run:
	\ \ top

test:
	\ \ +UVM_TESTNAME=\ top

clean:
	rm -rf work transcript vsim.wlf *.log *.jou

