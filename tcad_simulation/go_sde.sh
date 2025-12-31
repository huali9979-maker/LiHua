#!/bin/bash
# Script to run Sentaurus Structure Editor (SDE)
# This generates the 4H-SiC MOSFET device structure and mesh

echo "========================================"
echo "Running Sentaurus Structure Editor (SDE)"
echo "========================================"
echo ""

# Set Sentaurus environment (modify path according to your installation)
# export STROOT=/path/to/sentaurus/2022.03
# source $STROOT/bin/setsde

# Create output directory
mkdir -p output
cd output

echo "Building 4H-SiC MOSFET structure..."
echo ""

# Run SDE with the device structure script
sde -l ../sde_dvs.cmd

# Check if mesh was generated successfully
if [ -f "n1_msh.tdr" ]; then
    echo ""
    echo "✓ Device structure and mesh generated successfully!"
    echo "  Output file: n1_msh.tdr"
    echo ""
    
    # Visualize the structure (optional)
    # tecplot_sv n1_msh.tdr &
    
    echo "Next step: Run go_sdevice.sh to perform device simulations"
else
    echo ""
    echo "✗ Error: Mesh generation failed!"
    echo "  Please check the log files for errors."
    exit 1
fi

cd ..
echo ""
echo "SDE process completed."
echo "========================================"
