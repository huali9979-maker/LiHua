#!/bin/bash
# Master script to run complete simulation flow
# 4H-SiC MOSFET Total Dose Radiation Effects

echo ""
echo "###############################################################"
echo "#                                                             #"
echo "#  4H-SiC MOSFET Total Dose Radiation Effects Simulation     #"
echo "#  Complete Workflow Execution                               #"
echo "#                                                             #"
echo "###############################################################"
echo ""
echo "Device Specifications:"
echo "  - Technology: 4H-SiC Vertical DMOS"
echo "  - Breakdown Voltage: 1200V"
echo "  - Target Threshold Voltage: 2.7V"
echo "  - Target On-Resistance: 150 mΩ"
echo ""
echo "Radiation Doses:"
echo "  - Baseline (0 krad)"
echo "  - 100 krad"
echo "  - 200 krad"
echo "  - 300 krad"
echo "  - 500 krad"
echo ""
echo "###############################################################"
echo ""

# Check if Sentaurus is available
which sde > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "WARNING: Sentaurus tools not found in PATH"
    echo "Please ensure Sentaurus TCAD 2022 is properly installed and configured."
    echo ""
    echo "To set up Sentaurus environment:"
    echo "  export STROOT=/path/to/sentaurus/2022.03"
    echo "  source \$STROOT/bin/setsde"
    echo ""
    read -p "Do you want to continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Step 1: Run SDE
echo ""
echo "STEP 1: Running Sentaurus Structure Editor (SDE)"
echo "-------------------------------------------------------"
chmod +x go_sde.sh
./go_sde.sh

if [ $? -ne 0 ]; then
    echo "✗ SDE execution failed. Stopping workflow."
    exit 1
fi

# Step 2: Run SDevice for all doses
echo ""
echo "STEP 2: Running Sentaurus Device Simulations"
echo "-------------------------------------------------------"
chmod +x go_sdevice.sh
./go_sdevice.sh

if [ $? -ne 0 ]; then
    echo "✗ SDevice execution failed. Stopping workflow."
    exit 1
fi

# Step 3: Extract parameters and generate report
echo ""
echo "STEP 3: Extracting Parameters and Generating Report"
echo "-------------------------------------------------------"
chmod +x extract_parameters.py
python3 extract_parameters.py

if [ $? -ne 0 ]; then
    echo "✗ Parameter extraction failed."
    exit 1
fi

# Summary
echo ""
echo "###############################################################"
echo "#                                                             #"
echo "#  SIMULATION WORKFLOW COMPLETED SUCCESSFULLY                #"
echo "#                                                             #"
echo "###############################################################"
echo ""
echo "Output Files:"
echo "  1. Device Structure:"
echo "     - output/n1_msh.tdr (device mesh)"
echo ""
echo "  2. Simulation Results:"
echo "     - output/baseline_*.plt (baseline I-V curves)"
echo "     - output/rad_100krad_*.plt (100 krad results)"
echo "     - output/rad_200krad_*.plt (200 krad results)"
echo "     - output/rad_300krad_*.plt (300 krad results)"
echo "     - output/rad_500krad_*.plt (500 krad results)"
echo ""
echo "  3. Analysis Results:"
echo "     - output/radiation_effects_summary.png (plots)"
echo "     - output/radiation_effects_report.txt (detailed report)"
echo ""
echo "To visualize results:"
echo "  - Use Sentaurus Visual: tecplot_sv output/*.tdr"
echo "  - View plots: display output/radiation_effects_summary.png"
echo "  - Read report: cat output/radiation_effects_report.txt"
echo ""
echo "###############################################################"
