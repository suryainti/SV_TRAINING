# ================================
# PACKET Router UVM Repo Generator
# ================================

$root = "PACKET"

Write-Host "Creating PACKET directory structure..."

# -------------------------
# Create directory structure
# -------------------------
$dirs = @(
    "$root",
    "$root/docs",
    "$root/docs/chapters",
    "$root/docs/exercises",
    "$root/docs/examples",
    "$root/rtl",
    "$root/uvm_tb",
    "$root/uvm_tb/pkt",
    "$root/uvm_tb/seq",
    "$root/uvm_tb/seqr",
    "$root/uvm_tb/drv",
    "$root/uvm_tb/mon",
    "$root/uvm_tb/agent",
    "$root/uvm_tb/scb",
    "$root/uvm_tb/cov",
    "$root/uvm_tb/env",
    "$root/uvm_tb/test",
    "$root/uvm_tb/top",
    "$root/scripts",
    "$root/examples"
)

foreach ($d in $dirs) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

Write-Host "Directory structure created."

# -------------------------
# Helper function to write files
# -------------------------
function Write-File($path, $content) {
    $dir = Split-Path $path
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    Set-Content -Path $path -Value $content -Force
}

# -------------------------
# Create .gitignore
# -------------------------
Write-File "$root/.gitignore" @"
# Simulation artifacts
work/
transcript
vsim.wlf
*.log
*.jou
*.vcd
*.fsdb
*.ucdb

# Editor junk
*.swp
*.swo
*.tmp

# OS junk
.DS_Store
Thumbs.db

# Generated files
*.pdf
*.pptx
"@

# -------------------------
# Create README.md
# -------------------------
Write-File "$root/README.md" @"
# PACKET Router UVM Verification Environment

This repository contains a complete UVM verification environment for a 4-port packet router.

## Structure
- rtl/ — DUT, interface, CRC, assertions
- uvm_tb/ — Full UVM testbench
- docs/ — PPTs, PDFs, examples, test plan
- scripts/ — Makefile, regression script

## Running a Test
make run TEST=router_smoke_test

## Running Regression
./scripts/run_regression.sh
"@

# -------------------------
# Create RTL files
# -------------------------
Write-File "$root/rtl/router_if.sv" "<router_if.sv content will be inserted here>"
Write-File "$root/rtl/router_4p.sv" "<router_4p.sv content>"
Write-File "$root/rtl/router_assertions.sv" "<router_assertions.sv content>"
Write-File "$root/rtl/crc_pkg.sv" "<crc_pkg.sv content>"

# -------------------------
# Create UVM TB files
# -------------------------
Write-File "$root/uvm_tb/pkt/router_pkt.sv" "<router_pkt.sv content>"
Write-File "$root/uvm_tb/seq/router_seq.sv" "<router_seq.sv content>"
Write-File "$root/uvm_tb/seq/router_gen_seq.sv" "<router_gen_seq.sv content>"
Write-File "$root/uvm_tb/seq/router_vseq.sv" "<router_vseq.sv content>"
Write-File "$root/uvm_tb/seqr/router_sequencer.sv" "<router_sequencer.sv content>"
Write-File "$root/uvm_tb/seqr/router_vseqr.sv" "<router_vseqr.sv content>"
Write-File "$root/uvm_tb/drv/router_driver.sv" "<router_driver.sv content>"
Write-File "$root/uvm_tb/mon/router_in_monitor.sv" "<router_in_monitor.sv content>"
Write-File "$root/uvm_tb/mon/router_out_monitor.sv" "<router_out_monitor.sv content>"
Write-File "$root/uvm_tb/agent/router_agent.sv" "<router_agent.sv content>"
Write-File "$root/uvm_tb/scb/router_scoreboard.sv" "<router_scoreboard.sv content>"
Write-File "$root/uvm_tb/cov/router_cov.sv" "<router_cov.sv content>"
Write-File "$root/uvm_tb/env/router_env.sv" "<router_env.sv content>"
Write-File "$root/uvm_tb/test/router_base_test.sv" "<router_base_test.sv content>"
Write-File "$root/uvm_tb/test/router_smoke_test.sv" "<router_smoke_test.sv content>"
Write-File "$root/uvm_tb/test/router_rand_test.sv" "<router_rand_test.sv content>"
Write-File "$root/uvm_tb/test/router_crc_error_test.sv" "<router_crc_error_test.sv content>"
Write-File "$root/uvm_tb/test/router_back2back_test.sv" "<router_back2back_test.sv content>"
Write-File "$root/uvm_tb/test/router_reset_midpacket_test.sv" "<router_reset_midpacket_test.sv content>"
Write-File "$root/uvm_tb/test/router_len_corner_test.sv" "<router_len_corner_test.sv content>"
Write-File "$root/uvm_tb/top/top.sv" "<top.sv content>"

# -------------------------
# Create scripts
# -------------------------
Write-File "$root/scripts/Makefile" "<Makefile content>"
Write-File "$root/scripts/run_regression.sh" "<run_regression.sh content>"
Write-File "$root/scripts/compile.f" "<compile.f content>"

# -------------------------
# Create Markdown slide decks for all chapters
# -------------------------
for ($i = 1; $i -le 22; $i++) {
    $num = "{0:D2}" -f $i
    Write-File "$root/docs/chapters/Chapter${num}.md" "# Chapter $num Slide Deck`n`n<content will be generated>"
}

Write-Host "PACKET repo generation complete."