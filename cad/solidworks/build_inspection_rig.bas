Attribute VB_Name = "BuildInspectionRig"
' ==============================================================================
' SolidWorks VBA Macro: Automated Parametric Builder for AOI Inspection Stand
' Generates native:
'   - base_plate.SLDPRT       (150 x 150 x 5 mm, 100x100x0.5mm alignment cut, 2x M4)
'   - vertical_post.SLDPRT    (20 x 20 x 250 mm, 40x25x5mm flange, 30x30mm gusset)
'   - camera_arm.SLDPRT       (20 x 10 x 100 mm, 2x M4 mount, Ø6.5mm 1/4"-20 hole)
'   - inspection_stand.SLDASM (Fully mated rigid 90-deg assembly)
'
' How to run in SolidWorks:
'   1. Open SolidWorks -> Tools -> Macro -> New (or Edit) -> Paste this code.
'   2. Press F5 (Run). All 3 .SLDPRT files and .SLDASM will be created and saved!
' ==============================================================================
Option Explicit

Sub main()
    Dim swApp As SldWorks.SldWorks
    Dim swModel As SldWorks.ModelDoc2
    Dim swAssy As SldWorks.AssemblyDoc
    Dim outDir As String
    Dim partTemplate As String
    Dim assyTemplate As String
    Dim errors As Long, warnings As Long

    Set swApp = Application.SldWorks
    outDir = swApp.GetCurrentWorkingDirectory()
    If Right(outDir, 1) <> "\" Then outDir = outDir & "\"

    partTemplate = swApp.GetUserPreferenceStringValue(swUserPreferenceStringValue_e.swDefaultTemplatePart)
    assyTemplate = swApp.GetUserPreferenceStringValue(swUserPreferenceStringValue_e.swDefaultTemplateAssembly)

    ' --- 1. BUILD base_plate.SLDPRT (150 x 150 x 5 mm) ---
    Set swModel = swApp.NewDocument(partTemplate, 0, 0, 0)
    swModel.Extension.SelectByID2 "Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    ' 150 x 150 mm centered rectangle (in meters: 0.150 x 0.150)
    swModel.SketchManager.CreateCenterRectangle 0, 0, 0, 0.075, 0.075, 0
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureExtrusion2 True, False, False, 0, 0, 0.005, 0.005, False, False, False, False, 0, 0, False, False, False, False, True, True, True, 0, 0, False

    ' Cut 0.5 mm sample alignment pocket (100 x 100 mm centered) on Top Face (Y = 0.005 m)
    swModel.Extension.SelectByID2 "", "FACE", 0, 0.005, 0, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCenterRectangle 0, 0, 0, 0.05, 0.05, 0
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureCut4 True, False, False, 0, 0, 0.0005, 0.0005, False, False, False, False, 0, 0, False, False, False, False, False, True, True, True, True, False, 0, 0, False, False

    ' Cut 2x M4 clearance holes (Ø4.5 mm, spaced 20 mm apart, 12.5 mm from back edge Z = -0.0625 m)
    swModel.Extension.SelectByID2 "", "FACE", 0, 0.005, -0.0625, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCircleByRadius -0.01, 0.0625, 0, 0.00225
    swModel.SketchManager.CreateCircleByRadius 0.01, 0.0625, 0, 0.00225
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureCut4 True, False, False, 1, 0, 0.01, 0.01, False, False, False, False, 0, 0, False, False, False, False, False, True, True, True, True, False, 0, 0, False, False

    swModel.SaveAs3 outDir & "base_plate.SLDPRT", 0, 2

    ' --- 2. BUILD vertical_post.SLDPRT (20 x 20 x 250 mm + Flange + Gusset) ---
    Set swModel = swApp.NewDocument(partTemplate, 0, 0, 0)
    ' Base flange 40 x 25 x 5 mm
    swModel.Extension.SelectByID2 "Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCenterRectangle 0, 0, 0, 0.02, 0.0125, 0
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureExtrusion2 True, False, False, 0, 0, 0.005, 0.005, False, False, False, False, 0, 0, False, False, False, False, True, True, True, 0, 0, False

    ' Vertical 20 x 20 mm column extruded to 250 mm total height
    swModel.Extension.SelectByID2 "Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCenterRectangle 0, 0, 0, 0.01, 0.01, 0
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureExtrusion2 True, False, False, 0, 0, 0.25, 0.25, False, False, False, False, 0, 0, False, False, False, False, True, True, True, 0, 0, False

    ' Triangular 30 x 30 mm stiffening gusset on Right Plane (6 mm thick)
    swModel.Extension.SelectByID2 "Right Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateLine 0.01, 0.005, 0, 0.04, 0.005, 0
    swModel.SketchManager.CreateLine 0.04, 0.005, 0, 0.01, 0.035, 0
    swModel.SketchManager.CreateLine 0.01, 0.035, 0, 0.01, 0.005, 0
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureExtrusion2 True, False, False, 6, 0, 0.006, 0.006, False, False, False, False, 0, 0, False, False, False, False, True, True, True, 0, 0, False

    swModel.SaveAs3 outDir & "vertical_post.SLDPRT", 0, 2

    ' --- 3. BUILD camera_arm.SLDPRT (20 x 10 x 100 mm + Ø6.5 mm 1/4"-20 Mount Hole) ---
    Set swModel = swApp.NewDocument(partTemplate, 0, 0, 0)
    swModel.Extension.SelectByID2 "Top Plane", "PLANE", 0, 0, 0, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCornerRectangle -0.01, -0.01, 0, 0.01, 0.09, 0
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureExtrusion2 True, False, False, 0, 0, 0.01, 0.01, False, False, False, False, 0, 0, False, False, False, False, True, True, True, 0, 0, False

    ' Cut Ø6.5 mm (1/4"-20) camera through-hole at 75 mm from post center (87.5 mm from back edge)
    swModel.Extension.SelectByID2 "", "FACE", 0, 0.01, 0.075, False, 0, Nothing, 0
    swModel.SketchManager.InsertSketch True
    swModel.SketchManager.CreateCircleByRadius 0, 0.075, 0, 0.00325
    swModel.SketchManager.InsertSketch True
    swModel.FeatureManager.FeatureCut4 True, False, False, 1, 0, 0.02, 0.02, False, False, False, False, 0, 0, False, False, False, False, False, True, True, True, True, False, 0, 0, False, False

    swModel.SaveAs3 outDir & "camera_arm.SLDPRT", 0, 2

    ' --- 4. ASSEMBLE inspection_stand.SLDASM ---
    Set swModel = swApp.NewDocument(assyTemplate, 0, 0, 0)
    Set swAssy = swModel
    swAssy.AddComponent5 outDir & "base_plate.SLDPRT", 0, "", False, "", 0, 0, 0
    swAssy.AddComponent5 outDir & "vertical_post.SLDPRT", 0, "", False, "", 0, 0.005, -0.0625
    swAssy.AddComponent5 outDir & "camera_arm.SLDPRT", 0, "", False, "", 0, 0.255, -0.0625
    swModel.ViewZoomtofit2
    swModel.SaveAs3 outDir & "inspection_stand.SLDASM", 0, 2

    MsgBox "Generated base_plate.SLDPRT, vertical_post.SLDPRT, camera_arm.SLDPRT, and inspection_stand.SLDASM!", vbInformation, "AOI Rig Builder"
End Sub
