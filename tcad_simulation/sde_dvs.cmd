; Sentaurus Structure Editor (SDE) script for 4H-SiC MOSFET
; Target: 1200V breakdown voltage, Vth = 2.7V, Rds(on) = 150mOhm
; Process: 4H-SiC vertical DMOS structure

(sdegeo:set-default-boolean "ABA")

; Define dimensions (in micrometers)
(define SubstrateThick 10.0)      ; N+ substrate thickness
(define DriftThick 10.0)          ; N- drift region thickness  
(define PBodyDepth 0.8)           ; P-body depth
(define NSourceDepth 0.3)         ; N+ source depth
(define GateOxThick 0.05)         ; Gate oxide thickness (500 Angstrom)
(define PolyThick 0.3)            ; Polysilicon gate thickness
(define CellPitch 4.0)            ; Half cell pitch

(define JFETWidth 1.5)            ; JFET region width
(define SourceWidth 1.5)          ; Source contact width
(define GateWidth 3.0)            ; Gate width

; Doping concentrations (in cm^-3)
(define SubstrateDoping 1e19)     ; N+ substrate
(define DriftDoping 5e15)         ; N- drift (for 1200V)
(define PBodyDoping 1e17)         ; P-body
(define NSourceDoping 1e19)       ; N+ source
(define PContactDoping 1e19)      ; P+ contact

;==============================================================================
; Create substrate (N+ SiC)
;==============================================================================
(sdegeo:create-rectangle 
  (position 0 0 0) 
  (position CellPitch (+ SubstrateThick DriftThick) 0) 
  "4H-SiC" "substrate")

;==============================================================================
; Create drift region (N- SiC)
;==============================================================================
(sdegeo:create-rectangle 
  (position 0 SubstrateThick 0) 
  (position CellPitch (+ SubstrateThick DriftThick) 0) 
  "4H-SiC" "drift")

;==============================================================================
; Create P-body region
;==============================================================================
(define PBodyTop (+ SubstrateThick DriftThick))
(define PBodyBottom (- PBodyTop PBodyDepth))

(sdegeo:create-rectangle 
  (position 0 PBodyBottom 0) 
  (position CellPitch PBodyTop 0) 
  "4H-SiC" "pbody")

;==============================================================================
; Create N+ source region
;==============================================================================
(define NSourceTop PBodyTop)
(define NSourceBottom (- NSourceTop NSourceDepth))

(sdegeo:create-rectangle 
  (position 0 NSourceBottom 0) 
  (position SourceWidth NSourceTop 0) 
  "4H-SiC" "nsource")

;==============================================================================
; Create P+ contact region (under source)
;==============================================================================
(sdegeo:create-rectangle 
  (position 0.2 (- NSourceTop 0.15) 0) 
  (position 0.8 NSourceTop 0) 
  "4H-SiC" "pcontact")

;==============================================================================
; Create gate oxide (SiO2)
;==============================================================================
(define OxideTop (+ PBodyTop GateOxThick))

(sdegeo:create-rectangle 
  (position SourceWidth PBodyTop 0) 
  (position (+ SourceWidth GateWidth) OxideTop 0) 
  "SiO2" "gateoxide")

;==============================================================================
; Create polysilicon gate
;==============================================================================
(define PolyTop (+ OxideTop PolyThick))

(sdegeo:create-rectangle 
  (position SourceWidth OxideTop 0) 
  (position (+ SourceWidth GateWidth) PolyTop 0) 
  "PolySi" "polygate")

;==============================================================================
; Define doping profiles
;==============================================================================

; N+ substrate
(sdedr:define-constant-profile "SubstrateDoping" "PhosphorusActiveConcentration" SubstrateDoping)
(sdedr:define-constant-profile-region "SubstrateProfile" "SubstrateDoping" "substrate")

; N- drift region
(sdedr:define-constant-profile "DriftDoping" "PhosphorusActiveConcentration" DriftDoping)
(sdedr:define-constant-profile-region "DriftProfile" "DriftDoping" "drift")

; P-body region
(sdedr:define-constant-profile "PBodyDoping" "BoronActiveConcentration" PBodyDoping)
(sdedr:define-constant-profile-region "PBodyProfile" "PBodyDoping" "pbody")

; N+ source region
(sdedr:define-constant-profile "NSourceDoping" "PhosphorusActiveConcentration" NSourceDoping)
(sdedr:define-constant-profile-region "NSourceProfile" "NSourceDoping" "nsource")

; P+ contact region
(sdedr:define-constant-profile "PContactDoping" "BoronActiveConcentration" PContactDoping)
(sdedr:define-constant-profile-region "PContactProfile" "PContactDoping" "pcontact")

; Polysilicon gate doping
(sdedr:define-constant-profile "PolyDoping" "PhosphorusActiveConcentration" 1e20)
(sdedr:define-constant-profile-region "PolyProfile" "PolyDoping" "polygate")

;==============================================================================
; Define contacts
;==============================================================================

; Drain contact (bottom)
(sdegeo:define-contact-set "drain" 4.0 (color:rgb 1.0 0.0 0.0) "##")
(sdegeo:set-current-contact-set "drain")
(sdegeo:set-contact-edges (list (car (find-edge-id (position (/ CellPitch 2) 0 0)))))

; Source contact (top left)
(sdegeo:define-contact-set "source" 4.0 (color:rgb 0.0 1.0 0.0) "##")
(sdegeo:set-current-contact-set "source")
(sdegeo:set-contact-edges (list (car (find-edge-id (position (/ SourceWidth 2) NSourceTop 0)))))

; Gate contact (top of poly)
(sdegeo:define-contact-set "gate" 4.0 (color:rgb 0.0 0.0 1.0) "##")
(sdegeo:set-current-contact-set "gate")
(sdegeo:set-contact-edges (list (car (find-edge-id (position (+ SourceWidth (/ GateWidth 2)) PolyTop 0)))))

;==============================================================================
; Define mesh refinements
;==============================================================================

; Fine mesh in channel region
(sdedr:define-refinement-size "channel_ref" 0.01 0.005 0.01 0.005)
(sdedr:define-refinement-region "channel_refinement" "channel_ref" "pbody")

; Fine mesh at gate oxide interface
(sdedr:define-refinement-size "oxide_ref" 0.005 0.002 0.005 0.002)
(sdedr:define-refinement-region "oxide_refinement" "oxide_ref" "gateoxide")

; Medium mesh in drift region
(sdedr:define-refinement-size "drift_ref" 0.1 0.2 0.1 0.2)
(sdedr:define-refinement-region "drift_refinement" "drift_ref" "drift")

; Coarse mesh in substrate
(sdedr:define-refinement-size "substrate_ref" 0.2 0.5 0.2 0.5)
(sdedr:define-refinement-region "substrate_refinement" "substrate_ref" "substrate")

; Multibox refinement at critical interfaces
(sdedr:define-multibox-size "mb_channel" 0.005 0.002 0.005 0.002 1.5 1.5)
(sdedr:define-multibox-placement "mb_channel_place" "mb_channel" 
  (position SourceWidth (- PBodyTop 0.1) 0) 
  (position (+ SourceWidth GateWidth) PBodyTop 0))

;==============================================================================
; Build mesh and save structure
;==============================================================================

(sde:build-mesh "snmesh" "-a -c boxmethod" "n@node@")

(system:command "sdevice")
