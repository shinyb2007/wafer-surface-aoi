# SolidWorks Native CAD Generation Guide

> **Software Requirement:** **SolidWorks 2017 SP0 or newer** (tested against SolidWorks 2020–2026 APIs; requires `FeatureCut4` and `FeatureExtrusion2`).  
> **No SolidWorks license?** Use the ready-to-open B-Rep files in [`../step/inspection_stand.STEP`](../step/inspection_stand.STEP) (compatible with Fusion 360, Onshape, and FreeCAD) or 3D-print meshes in [`../stl/`](../stl/).

Native `.SLDPRT` and `.SLDASM` files use a proprietary binary format, so this directory ships a self-contained VBA builder macro (`build_inspection_rig.bas`) instead of binary blobs.

## Option 1: Run the Automated VBA Macro (Generates `.SLDPRT` & `.SLDASM`)

1. Open **SolidWorks (2017 or newer)** and confirm default Part/Assembly templates are configured under **Tools → Options → System Options → Default Templates**.
2. Go to **Tools → Macro → New**, save a macro file anywhere (e.g., `build_rig.swp`), and replace its contents with [`build_inspection_rig.bas`](build_inspection_rig.bas).
3. Press **F5** (or click **Run**).
4. The macro automatically creates `%USERPROFILE%\Desktop\wafer-surface-aoi-cad\` and saves:
   - `base_plate.SLDPRT` (`150 × 150 × 5 mm` base with `100 × 100 × 0.5 mm` sample pocket and `2× M4` holes)
   - `vertical_post.SLDPRT` (`20 × 20 × 250 mm` post with `40 × 25 × 5 mm` flange and `30 × 30 mm` gusset)
   - `camera_arm.SLDPRT` (`20 × 10 × 100 mm` arm with `Ø6.5 mm` `1/4"-20` optical mount)
   - `inspection_stand.SLDASM` (fully aligned assembly)

## Option 2: Direct STEP Import (30 Seconds)

1. In SolidWorks, click **File → Open** and select [`../step/inspection_stand.STEP`](../step/inspection_stand.STEP).
2. Click **File → Save All** to write native `.SLDPRT` and `.SLDASM` files directly to disk.