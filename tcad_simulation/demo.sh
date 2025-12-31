#!/bin/bash
# Demonstration script for 4H-SiC MOSFET radiation effects simulation
# This generates sample data and runs the analysis without requiring Sentaurus TCAD

echo ""
echo "###############################################################"
echo "#                                                             #"
echo "#  4H-SiC MOSFET Total Dose Radiation Effects                #"
echo "#  DEMONSTRATION MODE                                         #"
echo "#                                                             #"
echo "###############################################################"
echo ""
echo "This demonstration generates synthetic simulation data and"
echo "performs the complete parameter extraction and analysis."
echo ""
echo "For actual Sentaurus TCAD simulations, use run_all.sh"
echo ""
echo "###############################################################"
echo ""

# Check for Python
which python3 > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "✗ Error: Python 3 is required"
    exit 1
fi

# Check for required Python packages
echo "Checking Python dependencies..."
python3 -c "import numpy, matplotlib" 2>/dev/null
if [ $? -ne 0 ]; then
    echo "Installing required Python packages..."
    pip install numpy matplotlib --quiet
fi

# Step 1: Generate sample simulation data
echo ""
echo "STEP 1: Generating Sample Simulation Data"
echo "-------------------------------------------------------"
python3 generate_sample_data.py

if [ $? -ne 0 ]; then
    echo "✗ Data generation failed"
    exit 1
fi

# Step 2: Extract parameters and generate report
echo ""
echo "STEP 2: Extracting Parameters and Generating Report"
echo "-------------------------------------------------------"
python3 extract_parameters.py

if [ $? -ne 0 ]; then
    echo "✗ Parameter extraction failed"
    exit 1
fi

# Display results
echo ""
echo "###############################################################"
echo "#                                                             #"
echo "#  DEMONSTRATION COMPLETED SUCCESSFULLY                      #"
echo "#                                                             #"
echo "###############################################################"
echo ""
echo "Generated Files:"
echo ""
echo "  Simulation Data (synthetic):"
echo "    - output/baseline_*.plt"
echo "    - output/rad_100krad_*.plt"
echo "    - output/rad_200krad_*.plt"
echo "    - output/rad_300krad_*.plt"
echo "    - output/rad_500krad_*.plt"
echo ""
echo "  Analysis Results:"
echo "    - output/radiation_effects_summary.png"
echo "    - output/radiation_effects_report.txt"
echo ""
echo "-------------------------------------------------------"
echo ""

# Display report if available
if [ -f "output/radiation_effects_report.txt" ]; then
    echo "SIMULATION RESULTS SUMMARY:"
    echo ""
    cat output/radiation_effects_report.txt
fi

echo ""
echo "###############################################################"
echo ""
echo "To view the plots:"
echo "  - Linux: display output/radiation_effects_summary.png"
echo "  - Or open the file in any image viewer"
echo ""
echo "For actual TCAD simulations:"
echo "  1. Install Sentaurus TCAD 2022"
echo "  2. Set up environment (source \$STROOT/bin/setsde)"
echo "  3. Run: ./run_all.sh"
echo ""
echo "###############################################################"
