#!/usr/bin/env python3
"""
Extract Vth and Rds(on) from Sentaurus Device simulation results
For 4H-SiC MOSFET Total Dose Radiation Effects study
"""

import os
import re
import numpy as np
import matplotlib.pyplot as plt
from pathlib import Path

class SentaurusDataExtractor:
    """Extract and analyze data from Sentaurus .plt files"""
    
    def __init__(self, output_dir='output'):
        self.output_dir = Path(output_dir)
        self.results = {}
        
    def read_plt_file(self, filename):
        """Read Sentaurus .plt file and extract data"""
        filepath = self.output_dir / filename
        
        if not filepath.exists():
            print(f"Warning: File {filename} not found")
            return None
            
        data = {}
        with open(filepath, 'r') as f:
            lines = f.readlines()
            
        # Find header line
        header_idx = None
        for i, line in enumerate(lines):
            if line.strip().startswith('V'):  # Voltage header
                header_idx = i
                break
                
        if header_idx is None:
            return None
            
        # Parse header
        headers = lines[header_idx].strip().split()
        
        # Parse data
        values = {h: [] for h in headers}
        for line in lines[header_idx+1:]:
            if line.strip() and not line.startswith('#'):
                parts = line.strip().split()
                if len(parts) == len(headers):
                    for h, v in zip(headers, parts):
                        try:
                            values[h].append(float(v))
                        except ValueError:
                            pass
                            
        # Convert to numpy arrays
        for h in values:
            values[h] = np.array(values[h])
            
        return values
    
    def extract_vth(self, dose_name):
        """
        Extract threshold voltage (Vth) using constant current method
        Vth is defined as Vgs when Ids = 1e-6 A (at low Vds = 0.1V)
        """
        plt_file = f"{dose_name}_.plt"
        data = self.read_plt_file(plt_file)
        
        if data is None:
            return None
            
        # Look for gate voltage and drain current
        vgs_key = None
        ids_key = None
        
        for key in data.keys():
            if 'gate' in key.lower() or key in ['Vg', 'Vgs', 'Vgate']:
                vgs_key = key
            if key in ['Id', 'Ids']:
                ids_key = key
                
        if vgs_key is None or ids_key is None:
            # Try alternative approach - look in different current file
            plt_file = f"rad_{dose_name}_.plt" if dose_name != "baseline" else "baseline_.plt"
            data = self.read_plt_file(plt_file)
            if data is None:
                return None
                
        vgs = data.get(vgs_key, np.array([]))
        ids = data.get(ids_key, np.array([]))
        
        if len(vgs) == 0 or len(ids) == 0:
            return None
            
        # Extract Vth at Ids = 1e-6 A (1 µA)
        threshold_current = 1e-6
        
        # Find where current crosses threshold
        # Use absolute value to handle potential negative currents
        ids_abs = np.abs(ids)
        
        # Find points around threshold
        below = ids_abs < threshold_current
        above = ids_abs >= threshold_current
        
        if not any(above):
            # Current never reaches threshold - Vth is higher than sweep
            return vgs[-1]
            
        # Find crossing point
        cross_idx = np.where(above)[0][0]
        
        if cross_idx == 0:
            return vgs[0]
            
        # Linear interpolation between points
        vgs1, vgs2 = vgs[cross_idx-1], vgs[cross_idx]
        ids1, ids2 = ids_abs[cross_idx-1], ids_abs[cross_idx]
        
        if ids2 - ids1 == 0:
            vth = vgs1
        else:
            vth = vgs1 + (vgs2 - vgs1) * (threshold_current - ids1) / (ids2 - ids1)
            
        return vth
    
    def extract_rdson(self, dose_name):
        """
        Extract on-resistance (Rds(on))
        Rds(on) = Vds / Ids at Vgs = 10V, low Vds (linear region)
        Typically measured at Vds = 1V
        """
        plt_file = f"rdson_{dose_name}_.plt"
        data = self.read_plt_file(plt_file)
        
        if data is None:
            return None
            
        # Look for drain voltage and drain current
        vds_key = None
        ids_key = None
        
        for key in data.keys():
            if 'drain' in key.lower() or key in ['Vd', 'Vds', 'Vdrain']:
                vds_key = key
            if key in ['Id', 'Ids']:
                ids_key = key
                
        if vds_key is None or ids_key is None:
            return None
            
        vds = data[vds_key]
        ids = data[ids_key]
        
        if len(vds) == 0 or len(ids) == 0:
            return None
            
        # Find Rds(on) at Vds = 1V
        target_vds = 1.0
        
        # Find closest point to target Vds
        idx = np.argmin(np.abs(vds - target_vds))
        
        if np.abs(ids[idx]) < 1e-10:
            return None
            
        # Rds(on) = Vds / Ids
        rdson = vds[idx] / np.abs(ids[idx])
        
        # Convert to milliohms
        rdson_mohm = rdson * 1000
        
        return rdson_mohm
    
    def extract_all(self):
        """Extract parameters for all dose conditions"""
        doses = ['baseline', '100krad', '200krad', '300krad', '500krad']
        
        print("\n" + "="*60)
        print("PARAMETER EXTRACTION RESULTS")
        print("4H-SiC MOSFET Total Dose Radiation Effects")
        print("="*60 + "\n")
        
        results_table = []
        
        for dose in doses:
            vth = self.extract_vth(dose)
            rdson = self.extract_rdson(dose)
            
            self.results[dose] = {
                'vth': vth,
                'rdson': rdson
            }
            
            dose_val = 0 if dose == 'baseline' else int(dose.replace('krad', ''))
            
            vth_str = f"{vth:.3f} V" if vth is not None else "N/A"
            rdson_str = f"{rdson:.1f} mΩ" if rdson is not None else "N/A"
            
            print(f"Dose: {dose_val:3d} krad  |  Vth: {vth_str:>10s}  |  Rds(on): {rdson_str:>10s}")
            
            results_table.append({
                'dose': dose_val,
                'vth': vth,
                'rdson': rdson
            })
        
        print("\n" + "="*60 + "\n")
        
        return results_table
    
    def generate_plots(self, results_table):
        """Generate plots of Vth and Rds(on) vs dose"""
        doses = [r['dose'] for r in results_table]
        vths = [r['vth'] for r in results_table if r['vth'] is not None]
        rdsons = [r['rdson'] for r in results_table if r['rdson'] is not None]
        
        fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 5))
        
        # Vth vs Dose
        ax1.plot(doses[:len(vths)], vths, 'o-', linewidth=2, markersize=8, color='blue')
        ax1.set_xlabel('Total Dose (krad)', fontsize=12)
        ax1.set_ylabel('Threshold Voltage Vth (V)', fontsize=12)
        ax1.set_title('Vth vs Total Dose\n4H-SiC MOSFET (1200V, Target: 2.7V)', fontsize=13)
        ax1.grid(True, alpha=0.3)
        ax1.set_xlim(-20, 520)
        
        # Rds(on) vs Dose
        ax2.plot(doses[:len(rdsons)], rdsons, 's-', linewidth=2, markersize=8, color='red')
        ax2.set_xlabel('Total Dose (krad)', fontsize=12)
        ax2.set_ylabel('On-Resistance Rds(on) (mΩ)', fontsize=12)
        ax2.set_title('Rds(on) vs Total Dose\n4H-SiC MOSFET (1200V, Target: 150mΩ)', fontsize=13)
        ax2.grid(True, alpha=0.3)
        ax2.set_xlim(-20, 520)
        
        plt.tight_layout()
        
        # Save plot
        output_path = self.output_dir / 'radiation_effects_summary.png'
        plt.savefig(output_path, dpi=300, bbox_inches='tight')
        print(f"Plot saved to: {output_path}")
        
        plt.close()
    
    def save_summary_report(self, results_table):
        """Save detailed summary report"""
        report_path = self.output_dir / 'radiation_effects_report.txt'
        
        with open(report_path, 'w') as f:
            f.write("="*70 + "\n")
            f.write("4H-SiC MOSFET TOTAL DOSE RADIATION EFFECTS\n")
            f.write("Simulation Results Summary\n")
            f.write("="*70 + "\n\n")
            
            f.write("Device Specifications:\n")
            f.write("  - Technology: 4H-SiC Vertical DMOS\n")
            f.write("  - Breakdown Voltage: 1200V\n")
            f.write("  - Target Vth: 2.7V\n")
            f.write("  - Target Rds(on): 150 mΩ\n\n")
            
            f.write("-"*70 + "\n")
            f.write(f"{'Dose (krad)':<15} {'Vth (V)':<15} {'Rds(on) (mΩ)':<20} {'ΔVth (%)':<15}\n")
            f.write("-"*70 + "\n")
            
            baseline_vth = results_table[0]['vth']
            
            for r in results_table:
                dose = r['dose']
                vth = r['vth']
                rdson = r['rdson']
                
                vth_str = f"{vth:.3f}" if vth is not None else "N/A"
                rdson_str = f"{rdson:.1f}" if rdson is not None else "N/A"
                
                if vth is not None and baseline_vth is not None and baseline_vth != 0:
                    delta_vth = ((vth - baseline_vth) / baseline_vth) * 100
                    delta_str = f"{delta_vth:+.2f}%"
                else:
                    delta_str = "N/A"
                
                f.write(f"{dose:<15} {vth_str:<15} {rdson_str:<20} {delta_str:<15}\n")
            
            f.write("-"*70 + "\n\n")
            
            f.write("Key Observations:\n\n")
            
            # Vth trend
            if len(results_table) >= 2:
                vth_start = results_table[0]['vth']
                vth_end = results_table[-1]['vth']
                
                if vth_start and vth_end:
                    vth_change = vth_end - vth_start
                    vth_percent = (vth_change / vth_start) * 100
                    
                    f.write(f"1. Threshold Voltage Shift:\n")
                    f.write(f"   - Initial Vth (0 krad): {vth_start:.3f} V\n")
                    f.write(f"   - Final Vth (500 krad): {vth_end:.3f} V\n")
                    f.write(f"   - Total shift: {vth_change:+.3f} V ({vth_percent:+.1f}%)\n")
                    
                    if vth_change < 0:
                        f.write(f"   - Observation: Negative Vth shift indicates accumulation\n")
                        f.write(f"     of positive charge in oxide/interface\n")
                    else:
                        f.write(f"   - Observation: Positive Vth shift indicates accumulation\n")
                        f.write(f"     of negative charge or interface traps\n")
                    f.write("\n")
            
            # Rds(on) trend
            if len(results_table) >= 2:
                rdson_start = results_table[0]['rdson']
                rdson_end = results_table[-1]['rdson']
                
                if rdson_start and rdson_end:
                    rdson_change = rdson_end - rdson_start
                    rdson_percent = (rdson_change / rdson_start) * 100
                    
                    f.write(f"2. On-Resistance Change:\n")
                    f.write(f"   - Initial Rds(on) (0 krad): {rdson_start:.1f} mΩ\n")
                    f.write(f"   - Final Rds(on) (500 krad): {rdson_end:.1f} mΩ\n")
                    f.write(f"   - Total change: {rdson_change:+.1f} mΩ ({rdson_percent:+.1f}%)\n")
                    
                    if rdson_change > 0:
                        f.write(f"   - Observation: Rds(on) increases due to mobility\n")
                        f.write(f"     degradation from radiation-induced traps\n")
                    f.write("\n")
            
            f.write("3. Radiation Mechanisms:\n")
            f.write("   - Oxide trapped charge: Positive charge buildup in SiO2\n")
            f.write("   - Interface traps: Increased density at SiC/SiO2 interface\n")
            f.write("   - Mobility degradation: Enhanced scattering from traps\n\n")
            
            f.write("4. Design Implications:\n")
            f.write("   - For radiation-hard applications, consider:\n")
            f.write("     * Thinner gate oxides (reduced total trap volume)\n")
            f.write("     * Optimized oxide processing (reduced trap precursors)\n")
            f.write("     * Circuit-level compensation for Vth shifts\n")
            f.write("     * Periodic annealing in high-dose environments\n\n")
            
            f.write("="*70 + "\n")
            f.write("Report generated by extract_parameters.py\n")
            f.write("="*70 + "\n")
        
        print(f"\nDetailed report saved to: {report_path}")

def main():
    """Main extraction and analysis function"""
    
    print("\n" + "="*60)
    print("4H-SiC MOSFET Radiation Effects - Parameter Extraction")
    print("="*60)
    
    extractor = SentaurusDataExtractor()
    
    # Extract all parameters
    results_table = extractor.extract_all()
    
    # Generate plots
    print("\nGenerating plots...")
    try:
        extractor.generate_plots(results_table)
    except Exception as e:
        print(f"Warning: Could not generate plots: {e}")
    
    # Save summary report
    print("Generating summary report...")
    extractor.save_summary_report(results_table)
    
    print("\n" + "="*60)
    print("Extraction completed successfully!")
    print("="*60 + "\n")

if __name__ == "__main__":
    main()
