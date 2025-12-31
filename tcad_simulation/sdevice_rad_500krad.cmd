; Sentaurus Device simulation for 4H-SiC MOSFET
; Total Dose Radiation: 500 krad

Device SiC_MOSFET_500krad {
  
  File {
    Grid = "@tdr@"
    Parameter = "@parameter@"
    Plot = "@tdrdat@"
    Current = "@plot@"
    Output = "@log@"
  }
  
  Electrode {
    { Name="source" Voltage=0.0 }
    { Name="drain"  Voltage=0.0 }
    { Name="gate"   Voltage=0.0 }
  }
  
  Physics {
    
    ; Enable 4H-SiC material properties
    Material="4H-SiC" {
      
      ; Basic mobility models for SiC
      Mobility(
        DopingDependence
        HighFieldSaturation
        Enormal
        CarrierCarrierScattering
      )
      
      ; Recombination models
      Recombination(
        SRH(DopingDependence)
        Auger
        Band2Band(Model=Schenk)
      )
      
      ; Impact ionization for breakdown
      Hydrodynamic(eTemperature)
      
      EffectiveIntrinsicDensity(NoBandGapNarrowing)
    }
    
    ; Gate oxide physics
    Material="SiO2" {
      
      ; Dielectric properties
      Epsilon = 3.9
      
      ; Radiation-induced oxide traps (500 krad)
      ; Typical: ~1e11 to 1e12 trapped charges per krad
      Traps(
        ; Positive oxide trapped charge
        Donor Level FromMidBandGap
        EnergyMid=0.0 Density=5e13
        eXSection=1e-16 hXSection=1e-16
      )
      
      ; Tunneling models
      Tunneling(
        Model=NonLocal
        FN
        Direct
      )
    }
    
    ; Interface between SiC and SiO2
    Interface="4H-SiC/SiO2" {
      
      ; Fixed oxide charge (baseline + radiation-induced)
      ; Baseline: 2e11, Radiation: ~5e11 per 100 krad
      Charge(
        Uniform Concentration=2.7e12
      )
      
      ; Interface traps (increased by radiation)
      ; Baseline: 5e12, Additional: ~3e12 per 100 krad
      Traps(
        ; Acceptor-like interface traps
        Acceptor Level FromMidBandGap
        EnergyMid=0.3 Density=2.0e13
        eXSection=1e-15 hXSection=1e-15
      )
      
      Traps(
        ; Donor-like interface traps
        Donor Level FromMidBandGap
        EnergyMid=-0.3 Density=1.3e13
        eXSection=1e-15 hXSection=1e-15
      )
      
      ; Channel mobility reduction at interface
      MobilityInterface(
        SurfaceRoughness
        CoulombScattering
      )
    }
    
    ; Temperature
    Temperature = 300
    
    ; Enable thermionic emission for SiC
    ThermionicEmission
    
  }
  
  Plot {
    
    ; Basic electrical quantities
    eDensity hDensity
    eCurrent hCurrent
    eCurrent/Vector hCurrent/Vector
    ElectricField/Vector
    Potential
    SpaceCharge
    
    ; Doping
    Doping DonorConcentration AcceptorConcentration
    
    ; Mobility
    eMobility hMobility
    eVelocity hVelocity
    
    ; Generation/Recombination
    SRH Auger AvalancheGeneration
    eTrappedCharge hTrappedCharge
    
    ; Band structure
    BandGap
    ConductionBand ValenceBand
    eQuasiFermi hQuasiFermi
    
    ; Temperature
    Temperature
    
    ; Interface charges
    InterfaceCharge InterfaceTrappedCharge
    
    ; Current components
    eCurrent/Vector hCurrent/Vector
    Current/Vector
  }
  
  Math {
    
    ; Numerical methods
    Method=Blocked
    SubMethod=ParDiso
    
    ; Extrapolation schemes
    Extrapolate
    Derivatives
    
    ; Non-linear solver controls
    Iterations=15
    NotDamped=50
    
    ; Relative error control
    RelErrControl
    
    ; Direct current calculation
    DirectCurrent
    
    ; Avalanche multiplication
    Avalanche
    
    ; SRH recombination
    RecombinationModel=SRH
    
    ; Digits of accuracy
    Digits=6
    
    ; For convergence
    NoSRHperPotential
  }
  
  Solve {
    
    ; Initial solution with coupled Poisson-Drift-Diffusion
    Coupled(Iterations=100 LineSearchDamping=1e-4) { Poisson }
    Coupled { Poisson Electron Hole }
    
    ; Equilibrium
    NewCurrentFile="rad_500krad_"
    
    ; Gate voltage sweep to extract Vth (Vds = 0.1V)
    Quasistationary(
      InitialStep=0.1 MaxStep=0.2 MinStep=1e-4
      Goal { Name="gate" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }
    
    Quasistationary(
      InitialStep=0.1 MaxStep=0.2 MinStep=1e-4
      Goal { Name="drain" Voltage=0.1 }
    ) { Coupled { Poisson Electron Hole } }
    
    Quasistationary(
      InitialStep=0.2 MaxStep=0.5 MinStep=1e-4
      Goal { Name="gate" Voltage=6.0 }
    ) { Coupled { Poisson Electron Hole } 
        Plot(Time=(Range=(0 1) Intervals=30))
    }
    
    ; Extract Rds(on) at Vgs = 10V, Vds sweep
    NewCurrentFile="rdson_500krad_"
    
    Quasistationary(
      InitialStep=0.2 MaxStep=0.5 MinStep=1e-4
      Goal { Name="gate" Voltage=10.0 }
    ) { Coupled { Poisson Electron Hole } }
    
    Quasistationary(
      InitialStep=0.1 MaxStep=0.5 MinStep=1e-4
      Goal { Name="drain" Voltage=5.0 }
    ) { Coupled { Poisson Electron Hole }
        Plot(Time=(Range=(0 1) Intervals=30))
    }
    
    ; Blocking voltage at Vds = 600V (radiation stability test)
    NewCurrentFile="blocking_500krad_"
    
    Quasistationary(
      InitialStep=0.5 MaxStep=1.0 MinStep=1e-4
      Goal { Name="gate" Voltage=0.0 }
    ) { Coupled { Poisson Electron Hole } }
    
    Quasistationary(
      InitialStep=0.1 MaxStep=0.5 MinStep=1e-4
      Goal { Name="drain" Voltage=0.1 }
    ) { Coupled { Poisson Electron Hole } }
    
    Quasistationary(
      InitialStep=5 MaxStep=50 MinStep=0.1
      Goal { Name="drain" Voltage=600 }
    ) { Coupled { Poisson Electron Hole }
        Plot(Time=(Range=(0 1) Intervals=30))
    }
  }
}
