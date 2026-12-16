# Native SolidWorks Files Setup Guide

Because SolidWorks `.SLDPRT` and `.SLDASM` files use a proprietary binary container format that requires a running SolidWorks kernel to serialize, this repository provides **two instant ways** to generate native `.SLDPRT` and `.SLDASM` files on your Windows machine:

## Method A: One-Click STEP Import (Recommended — 30 Seconds)
1. Open SolidWorks and click **File → Open**.
2. Select `cad/step/inspection_stand.STEP` (set file filter to *STEP AP203/214*).
3. SolidWorks automatically imports all solid components (`base_plate`, `vertical_post`, `camera_arm`) with exact millimeter geometry and cylindrical holes.
4. Click **File → Save All** into `cad/solidworks/` to save native `base_plate.SLDPRT`, `vertical_post.SLDPRT`, `camera_arm.SLDPRT`, and `inspection_stand.SLDASM`.
*(Optional: Right-click any imported body → **FeatureWorks → Recognize Features** to convert into editable SolidWorks Boss-Extrude and Cut-Extrude trees.)*

## Method B: Automated SolidWorks VBA Macro
1. Open SolidWorks → **Tools → Macro → New**, save into `cad/solidworks/build_inspection_rig.swp`.
2. Paste the contents of `cad/solidworks/build_inspection_rig.bas` and press **F5 (Run)**.
3. The macro automatically sketches, extrudes, cuts, mates, and saves all four native SolidWorks files (`base_plate.SLDPRT`, `vertical_post.SLDPRT`, `camera_arm.SLDPRT`, and `inspection_stand.SLDASM`).
