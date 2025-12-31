#!/usr/bin/env python3
"""
Generate sample simulation data for demonstration purposes
This simulates the expected output from Sentaurus Device
"""

import os
import numpy as np
from pathlib import Path

def generate_iv_data(vgs_range, vds, dose_krad=0):
    """
    Generate realistic I-V characteristics for 4H-SiC MOSFET
    with radiation effects
    """
    
    # Baseline parameters (no radiation)
    vth_baseline = 2.7  # V
    k = 5e-3  # transconductance parameter
    lambda_param = 0.01  # channel length modulation
    
    # Radiation-induced parameter shifts
    # Positive oxide charge causes negative Vth shift
    # Interface traps cause positive Vth shift (typically dominant)
    delta_vth = dose_krad * 0.002  # +2mV per krad
    
    vth = vth_baseline + delta_vth
    
    # Calculate drain current
    vgs = np.array(vgs_range)
    ids = np.zeros_like(vgs)
    
    for i, vg in enumerate(vgs):
        if vg < vth:
            # Subthreshold region
            ids[i] = 1e-12 * np.exp((vg - vth) / 0.1)
        elif vg - vth < vds:
            # Saturation region
            ids[i] = 0.5 * k * (vg - vth)**2 * (1 + lambda_param * vds)
        else:
            # Linear region
            ids[i] = k * ((vg - vth) * vds - 0.5 * vds**2) * (1 + lambda_param * vds)
    
    # Add mobility degradation effect (increases with dose)
    mobility_degradation = 1.0 - (dose_krad * 0.0001)
    ids = ids * mobility_degradation
    
    return vgs, ids

def generate_rdson_data(vds_range, vgs, dose_krad=0):
    """
    Generate I-V data for Rds(on) extraction
    """
    
    vth_baseline = 2.7
    delta_vth = dose_krad * 0.002
    vth = vth_baseline + delta_vth
    
    # Baseline Rds(on) = 150 mOhm
    rdson_baseline = 0.150  # Ohms
    
    # Radiation increases Rds(on) due to mobility degradation
    # Approximately 2% increase per 100 krad
    rdson_increase = dose_krad * 0.0002  # 0.02% per krad
    rdson = rdson_baseline * (1 + rdson_increase)
    
    vds = np.array(vds_range)
    ids = np.zeros_like(vds)
    
    # Linear region - use simple Ohm's law at low Vds (fully on)
    # At Vgs = 10V, device is fully enhanced
    if vgs > vth:
        for i, vd in enumerate(vds):
            # In deep linear region, approximately Ohmic
            # I = V / R with some channel resistance modulation
            if vd < 2.0:  # Linear region
                ids[i] = vd / rdson
            else:  # Transition toward saturation
                # Simple saturation model
                ids[i] = 2.0 / rdson * (1 + 0.01 * (vd - 2.0))
    
    return vds, ids

def generate_blocking_data(vds_range, vgs, dose_krad=0):
    """
    Generate blocking characteristic (off-state leakage)
    """
    
    vds = np.array(vds_range)
    
    # Off-state leakage (very low)
    # Increases slightly with radiation
    leakage_baseline = 1e-9  # 1 nA
    leakage_increase = dose_krad * 1e-12  # Slight increase with dose
    
    ids = leakage_baseline + leakage_increase + vds * 1e-12
    
    return vds, ids

def write_plt_file(filename, vgs, vds, ids, comment=""):
    """Write data in Sentaurus .plt format"""
    
    with open(filename, 'w') as f:
        f.write(f"# Sentaurus Device Simulation Output\n")
        f.write(f"# {comment}\n")
        f.write(f"# \n")
        f.write(f"Vgate Vdrain Id\n")
        
        for vg, vd, id_val in zip(vgs, vds, ids):
            f.write(f"{vg:12.6e} {vd:12.6e} {id_val:12.6e}\n")

def main():
    """Generate sample data for all simulation cases"""
    
    # Create output directory
    output_dir = Path("output")
    output_dir.mkdir(exist_ok=True)
    
    print("\n" + "="*60)
    print("Generating Sample Simulation Data")
    print("4H-SiC MOSFET Total Dose Radiation Effects")
    print("="*60 + "\n")
    
    doses = {
        'baseline': 0,
        '100krad': 100,
        '200krad': 200,
        '300krad': 300,
        '500krad': 500
    }
    
    for dose_name, dose_krad in doses.items():
        print(f"Generating data for {dose_name} ({dose_krad} krad)...")
        
        # Transfer characteristics (Vth extraction)
        vgs_range = np.linspace(0, 6, 100)
        vds_fixed = 0.1
        vgs, ids = generate_iv_data(vgs_range, vds_fixed, dose_krad)
        
        filename = output_dir / f"{dose_name}_.plt"
        write_plt_file(
            filename,
            vgs,
            np.full_like(vgs, vds_fixed),
            ids,
            f"Transfer characteristics at Vds={vds_fixed}V, Dose={dose_krad}krad"
        )
        
        # Rds(on) extraction
        vds_range = np.linspace(0, 5, 100)
        vgs_fixed = 10.0
        vds, ids_rdson = generate_rdson_data(vds_range, vgs_fixed, dose_krad)
        
        filename = output_dir / f"rdson_{dose_name}_.plt"
        write_plt_file(
            filename,
            np.full_like(vds, vgs_fixed),
            vds,
            ids_rdson,
            f"Output characteristics at Vgs={vgs_fixed}V, Dose={dose_krad}krad"
        )
        
        # Blocking characteristics
        vds_range_block = np.linspace(0, 600, 100)
        vgs_off = 0.0
        vds_block, ids_block = generate_blocking_data(vds_range_block, vgs_off, dose_krad)
        
        filename = output_dir / f"blocking_{dose_name}_.plt"
        write_plt_file(
            filename,
            np.full_like(vds_block, vgs_off),
            vds_block,
            ids_block,
            f"Blocking characteristics at Vgs={vgs_off}V, Dose={dose_krad}krad"
        )
    
    print("\n✓ Sample data generation completed!")
    print(f"  Output directory: {output_dir}")
    print(f"  Generated files: {len(list(output_dir.glob('*.plt')))} .plt files")
    print("\n" + "="*60 + "\n")

if __name__ == "__main__":
    main()
