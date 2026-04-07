$makefile = @"
SIM = vsim
VLOG = vlog
VSIM_FLAGS = -c -do \"run -all; quit\"

all: compile run

compile:
	\$(VLOG) -f scripts/compile.f

run:
	\$(SIM) \$(VSIM_FLAGS) top

test:
	\$(SIM) \$(VSIM_FLAGS) +UVM_TESTNAME=\$(TEST) top

clean:
	rm -rf work transcript vsim.wlf *.log *.jou

"@
Write-File "$root\scripts\Makefile" $makefile

