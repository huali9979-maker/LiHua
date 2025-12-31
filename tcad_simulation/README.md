# 4H-SiC MOSFET Total Dose Radiation Effects Simulation

## Overview

This project provides a complete Sentaurus TCAD 2022 simulation framework for studying total dose radiation effects in 4H-SiC power MOSFETs. The simulation evaluates threshold voltage (Vth) and on-resistance (Rds(on)) degradation under various radiation doses.

## Device Specifications

- **Technology**: 4H-SiC Vertical DMOS Structure
- **Breakdown Voltage**: 1200V
- **Target Threshold Voltage**: Vth = 2.7V
- **Target On-Resistance**: Rds(on) = 150mΩ
- **Gate Oxide**: SiO₂ (500Å thickness)

## Radiation Dose Levels

The simulation covers the following total ionizing dose (TID) levels:

1. **Baseline**: 0 krad (no radiation)
2. **Low Dose**: 100 krad
3. **Medium Dose**: 200 krad
4. **High Dose**: 300 krad
5. **Very High Dose**: 500 krad

## File Structure

```
tcad_simulation/
├── README.md                      # This file
├── sde_dvs.cmd                   # SDE device structure definition
├── sdevice_des.cmd               # Baseline SDevice simulation
├── sdevice_rad_100krad.cmd       # 100 krad radiation simulation
├── sdevice_rad_200krad.cmd       # 200 krad radiation simulation
├── sdevice_rad_300krad.cmd       # 300 krad radiation simulation
├── sdevice_rad_500krad.cmd       # 500 krad radiation simulation
├── 4H-SiC.par                    # Material parameter file
├── go_sde.sh                     # Script to run SDE
├── go_sdevice.sh                 # Script to run all SDevice simulations
├── extract_parameters.py         # Parameter extraction script
├── run_all.sh                    # Master execution script
└── output/                       # Output directory (created during execution)
```

## Requirements

### Software
- **Sentaurus TCAD 2022** or later
  - Sentaurus Structure Editor (SDE)
  - Sentaurus Device (SDevice)
  - Sentaurus Visual (for visualization)

### Python Dependencies
```bash
pip install numpy matplotlib
```

### System Requirements
- Linux operating system (RHEL/CentOS/Ubuntu)
- At least 8GB RAM
- 10GB free disk space

## Installation and Setup

### 1. Set Up Sentaurus Environment

Add the following to your `.bashrc` or run before execution:

```bash
export STROOT=/path/to/sentaurus/2022.03
source $STROOT/bin/setsde
```

Replace `/path/to/sentaurus/2022.03` with your actual Sentaurus installation path.

### 2. Verify Installation

```bash
which sde
which sdevice
```

Both commands should return valid paths.

## Usage

### Quick Start (Recommended)

Run the complete workflow with one command:

```bash
chmod +x run_all.sh
./run_all.sh
```

This will:
1. Generate the device structure and mesh
2. Run simulations for all radiation doses
3. Extract parameters and generate reports

### Step-by-Step Execution

#### Step 1: Generate Device Structure

```bash
chmod +x go_sde.sh
./go_sde.sh
```

**Output**: `output/n1_msh.tdr` (device mesh file)

#### Step 2: Run Device Simulations

```bash
chmod +x go_sdevice.sh
./go_sdevice.sh
```

**Output**: Multiple `.plt` files containing I-V characteristics for each dose

#### Step 3: Extract Parameters and Generate Report

```bash
python3 extract_parameters.py
```

**Output**: 
- `output/radiation_effects_summary.png` (plots)
- `output/radiation_effects_report.txt` (detailed report)

## Simulation Details

### Device Structure (SDE)

The SDE script (`sde_dvs.cmd`) creates a vertical DMOS structure with:

- **Substrate**: N+ 4H-SiC (1×10¹⁹ cm⁻³, 10µm thick)
- **Drift Region**: N- 4H-SiC (5×10¹⁵ cm⁻³, 10µm thick) - optimized for 1200V
- **P-Body**: P-type (1×10¹⁷ cm⁻³, 0.8µm deep)
- **N+ Source**: N-type (1×10¹⁹ cm⁻³, 0.3µm deep)
- **Gate Oxide**: SiO₂ (500Å thickness)
- **Polysilicon Gate**: Heavily doped

### Physics Models

#### 4H-SiC Material Models

- **Mobility**: 
  - Doping dependence
  - High field saturation
  - Normal field (Enormal) effects
  - Carrier-carrier scattering

- **Recombination**:
  - Shockley-Read-Hall (SRH) with doping dependence
  - Auger recombination
  - Band-to-band tunneling (Schenk model)

- **Impact Ionization**: For breakdown voltage simulation

#### Radiation Effects Models

The radiation simulations include:

1. **Oxide Trapped Charge**:
   - Positive charge buildup in SiO₂
   - Density increases with dose (~1×10¹¹ cm⁻² per krad)

2. **Interface Traps**:
   - Both acceptor-like and donor-like traps
   - Density increases at SiC/SiO₂ interface
   - Energy levels at ±0.3 eV from mid-bandgap

3. **Charge Scaling**:
   - 100 krad: Qox ≈ 7×10¹¹ cm⁻², Dit ≈ 8×10¹² cm⁻²
   - 200 krad: Qox ≈ 1.2×10¹² cm⁻², Dit ≈ 1.1×10¹³ cm⁻²
   - 300 krad: Qox ≈ 1.7×10¹² cm⁻², Dit ≈ 1.4×10¹³ cm⁻²
   - 500 krad: Qox ≈ 2.7×10¹² cm⁻², Dit ≈ 2.0×10¹³ cm⁻²

### Electrical Characterization

Each simulation performs three main measurements:

1. **Transfer Characteristics** (Vth extraction):
   - Vds = 0.1V (low drain bias)
   - Vgs sweep: 0V → 6V
   - Vth extracted at Ids = 1µA

2. **On-Resistance** (Rds(on) extraction):
   - Vgs = 10V (fully on)
   - Vds sweep: 0V → 5V
   - Rds(on) = Vds/Ids at Vds = 1V

3. **Blocking Capability**:
   - Vgs = 0V (off state)
   - Vds sweep: 0V → 600V
   - Verifies 1200V rating with safety margin

## Output Files

### Device Structure Files
- `n1_msh.tdr`: Device mesh with geometry and doping profiles

### Simulation Results Files
- `baseline_*.plt`: Baseline I-V characteristics
- `rad_100krad_*.plt`: 100 krad I-V characteristics
- `rad_200krad_*.plt`: 200 krad I-V characteristics
- `rad_300krad_*.plt`: 300 krad I-V characteristics
- `rad_500krad_*.plt`: 500 krad I-V characteristics
- `*.tdr`: 2D/3D plot files for each simulation point

### Analysis Files
- `radiation_effects_summary.png`: Plots showing Vth and Rds(on) vs dose
- `radiation_effects_report.txt`: Detailed analysis report

## Visualization

### Using Sentaurus Visual

```bash
tecplot_sv output/n1_msh.tdr
```

### Using Python

The `extract_parameters.py` script automatically generates plots showing:
- Threshold voltage shift vs radiation dose
- On-resistance degradation vs radiation dose

## Expected Results

### Typical Radiation-Induced Effects

1. **Threshold Voltage Shift**:
   - Positive oxide charge → Negative Vth shift
   - Interface traps → Positive Vth shift
   - Net effect depends on dominant mechanism

2. **On-Resistance Increase**:
   - Mobility degradation from interface traps
   - Typically 5-20% increase at 500 krad

3. **Leakage Current**:
   - May increase slightly due to trap-assisted tunneling

## Troubleshooting

### Common Issues

#### 1. "Command not found: sde"
**Solution**: Set up Sentaurus environment variables (see Installation section)

#### 2. Convergence problems
**Solution**: 
- Check mesh quality in SDE
- Reduce voltage step sizes in SDevice
- Enable line search damping

#### 3. Missing output files
**Solution**: 
- Check log files (*.log) for errors
- Verify file permissions
- Ensure sufficient disk space

#### 4. Python errors
**Solution**:
```bash
pip install --upgrade numpy matplotlib
```

## Customization

### Adjusting Device Parameters

Edit `sde_dvs.cmd` to modify:
- Drift region doping (affects breakdown voltage)
- P-body doping (affects Vth)
- Gate oxide thickness (affects Vth and gate capacitance)
- Device dimensions

### Adjusting Radiation Models

Edit `sdevice_rad_*.cmd` files to modify:
- Oxide trap density
- Interface trap density
- Trap energy levels
- Cross sections

### Changing Simulation Conditions

Edit the `Solve` section in SDevice files to modify:
- Voltage sweep ranges
- Step sizes
- Measurement points

## References

1. Sentaurus Device User Guide, Synopsys, 2022
2. "Radiation Effects in SiC Power Devices", IEEE Trans. Nucl. Sci.
3. "4H-SiC Power MOSFET Modeling", Solid-State Electronics
4. "Total Ionizing Dose Effects in SiC", IEEE Trans. Device Mat. Rel.

## Support and Contact

For issues related to:
- **Sentaurus TCAD**: Contact Synopsys support
- **This simulation framework**: Check log files and documentation

## License

This simulation framework is provided for educational and research purposes.

## Version History

- **v1.0** (2024): Initial release
  - Complete 4H-SiC MOSFET structure
  - Five radiation dose levels
  - Automated parameter extraction
  - Comprehensive reporting

## Acknowledgments

Based on published 4H-SiC MOSFET designs and radiation effects studies from leading semiconductor research institutions.
