#!/bin/bash
# Script to run Sentaurus Device simulations for all radiation doses
# Simulates baseline and 100krad, 200krad, 300krad, 500krad total dose

echo "================================================"
echo "Running Sentaurus Device Simulations"
echo "4H-SiC MOSFET Total Dose Radiation Effects"
echo "================================================"
echo ""

# Set Sentaurus environment (modify path according to your installation)
# export STROOT=/path/to/sentaurus/2022.03
# source $STROOT/bin/setsde

# Check if mesh file exists
if [ ! -f "output/n1_msh.tdr" ]; then
    echo "✗ Error: Mesh file not found!"
    echo "  Please run go_sde.sh first to generate the device structure."
    exit 1
fi

# Create results directory
mkdir -p results
cd output

echo "Starting simulations..."
echo ""

# Baseline simulation (no radiation)
echo "1. Running baseline simulation (no radiation)..."
sdevice -p ../4H-SiC.par \
        -g n1_msh.tdr \
        -o baseline \
        ../sdevice_des.cmd > baseline.log 2>&1

if [ $? -eq 0 ]; then
    echo "   ✓ Baseline simulation completed"
else
    echo "   ✗ Baseline simulation failed - check baseline.log"
fi
echo ""

# 100 krad simulation
echo "2. Running 100 krad radiation simulation..."
sdevice -p ../4H-SiC.par \
        -g n1_msh.tdr \
        -o rad_100krad \
        ../sdevice_rad_100krad.cmd > rad_100krad.log 2>&1

if [ $? -eq 0 ]; then
    echo "   ✓ 100 krad simulation completed"
else
    echo "   ✗ 100 krad simulation failed - check rad_100krad.log"
fi
echo ""

# 200 krad simulation
echo "3. Running 200 krad radiation simulation..."
sdevice -p ../4H-SiC.par \
        -g n1_msh.tdr \
        -o rad_200krad \
        ../sdevice_rad_200krad.cmd > rad_200krad.log 2>&1

if [ $? -eq 0 ]; then
    echo "   ✓ 200 krad simulation completed"
else
    echo "   ✗ 200 krad simulation failed - check rad_200krad.log"
fi
echo ""

# 300 krad simulation
echo "4. Running 300 krad radiation simulation..."
sdevice -p ../4H-SiC.par \
        -g n1_msh.tdr \
        -o rad_300krad \
        ../sdevice_rad_300krad.cmd > rad_300krad.log 2>&1

if [ $? -eq 0 ]; then
    echo "   ✓ 300 krad simulation completed"
else
    echo "   ✗ 300 krad simulation failed - check rad_300krad.log"
fi
echo ""

# 500 krad simulation
echo "5. Running 500 krad radiation simulation..."
sdevice -p ../4H-SiC.par \
        -g n1_msh.tdr \
        -o rad_500krad \
        ../sdevice_rad_500krad.cmd > rad_500krad.log 2>&1

if [ $? -eq 0 ]; then
    echo "   ✓ 500 krad simulation completed"
else
    echo "   ✗ 500 krad simulation failed - check rad_500krad.log"
fi
echo ""

echo "================================================"
echo "All simulations completed!"
echo ""
echo "Output files are in the 'output' directory:"
echo "  - baseline_*.plt (baseline I-V curves)"
echo "  - rad_100krad_*.plt (100 krad I-V curves)"
echo "  - rad_200krad_*.plt (200 krad I-V curves)"
echo "  - rad_300krad_*.plt (300 krad I-V curves)"
echo "  - rad_500krad_*.plt (500 krad I-V curves)"
echo ""
echo "Next step: Run extract_parameters.py to extract Vth and Rds(on)"
echo "================================================"

cd ..
